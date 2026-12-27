///|
#derive(Debug, Eq)
pub(all) enum Phase {
  Ready
  PreviewWait
  FinalWait
  Done
  Broken
}

///|
pub extend Phase with Eq::{equal, not_equal}

///|
pub extend Phase with @debug.Debug::{to_repr}

///|
#derive(Debug, Eq)
pub(all) enum Action {
  NeedInput
  Send(Bytes)
  Unchanged
  Adapted(Message)
  Rejected(Int32, String)
}

///|
pub extend Action with Eq::{equal, not_equal}

///|
pub extend Action with @debug.Debug::{to_repr}

///|
pub struct ClientSession {
  mut phase : Phase
  verb : Method
  original : Message
  preview_size : Int32?
  allow_204 : Bool
  mut remaining : Bytes
  mut preview_finished : Bool
  decoder : Decoder
}

///|
pub fn new_session(
  request : Message,
  preview~ : Int32? = None,
  allow_204~ : Bool = true,
  bounds~ : Limits = limits(),
) -> Result[ClientSession, ProtocolError] {
  let verb = match request.start {
    Request(m, _) => m
    _ => return Err(Malformed("session requires request", 0))
  }
  if preview is Some(n) && (n < 0 || n > bounds.max_body) {
    return Err(LimitExceeded("invalid preview size"))
  }
  // The budget applies to the complete transaction, not just its preview.
  if request.body.length() > bounds.max_body {
    return Err(LimitExceeded("body length"))
  }
  if verb == Options && preview is Some(_) {
    return Err(Malformed("OPTIONS cannot use Preview", 0))
  }
  match validate_message(request) {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  if request.ieof || header(request.headers, "Preview") is Some(_) {
    return Err(Malformed("session owns Preview framing", 0))
  }
  Ok({
    phase: Ready,
    verb,
    original: request,
    preview_size: preview,
    allow_204,
    remaining: b"",
    preview_finished: false,
    decoder: new_decoder(bounds~),
  })
}

///|
pub fn ClientSession::phase(self : ClientSession) -> Phase {
  self.phase
}

///|
pub fn ClientSession::start(
  self : ClientSession,
) -> Result[Bytes, ProtocolError] {
  if self.phase != Ready {
    return Err(Malformed("session already started", 0))
  }
  let headers = self.original.headers.filter(pair => {
    pair.0.to_lower() != "allow"
  })
  if self.allow_204 {
    headers.push(("Allow", "204"))
  }
  let mut body = self.original.body
  let mut ieof = false
  if self.preview_size is Some(n) && self.original.body_kind != NoBody {
    headers.push(("Preview", n.to_string()))
    let count = if body.length() < n { body.length() } else { n }
    self.preview_finished = count == body.length()
    self.remaining = bytes_slice(body, count, body.length())
    body = bytes_slice(body, 0, count)
    ieof = self.preview_finished
  }
  let request = message(
    self.original.start,
    headers~,
    request_headers=self.original.request_headers,
    response_headers=self.original.response_headers,
    body_kind=self.original.body_kind,
    body~,
    ieof~,
    trailers=if self.preview_size is Some(_) && !self.preview_finished {
      []
    } else {
      self.original.trailers
    },
  )
  match
    encode(
      request,
      bounds=self.decoder.bounds,
      chunk_size=if self.decoder.bounds.max_chunk < 8192 {
        self.decoder.bounds.max_chunk
      } else {
        8192
      },
    ) {
    Ok(bytes) => {
      self.phase = if self.preview_size is Some(_) &&
        self.original.body_kind != NoBody {
        PreviewWait
      } else {
        FinalWait
      }
      Ok(bytes)
    }
    Err(e) => {
      self.phase = Broken
      Err(e)
    }
  }
}

///|
fn ClientSession::handle(
  self : ClientSession,
  response : Message,
) -> Result[Action, ProtocolError] {
  let (status, reason) = match response.start {
    Response(code, text) => (code, text)
    _ => return Err(Malformed("server sent a request", 0))
  }
  if status == 100 {
    if self.phase != PreviewWait || self.preview_finished {
      return Err(Malformed("100 Continue outside unfinished preview", 0))
    }
    self.phase = FinalWait
    match
      encode_chunks(
        self.remaining,
        chunk_size=if self.decoder.bounds.max_chunk < 8192 {
          self.decoder.bounds.max_chunk
        } else {
          8192
        },
        trailers=self.original.trailers,
      ) {
      Ok(wire) => {
        self.remaining = b""
        return Ok(Send(wire))
      }
      Err(e) => return Err(e)
    }
  }
  if status < 200 {
    return Err(Malformed("unsupported informational response", 0))
  }
  if self.phase != PreviewWait && self.phase != FinalWait {
    return Err(Malformed("response after transaction completion", 0))
  }
  if status == 204 && self.phase != PreviewWait && !self.allow_204 {
    return Err(Malformed("unadvertised 204 outside preview", 0))
  }
  if status == 200 || status == 204 {
    match header(response.headers, "ISTag") {
      Some(tag) if valid_istag(tag) => ()
      _ =>
        return Err(Malformed("successful adaptation requires quoted ISTag", 0))
    }
  }
  if self.verb == Respmod &&
    (response.request_headers is Some(_) || response.body_kind == RequestBody) {
    return Err(Malformed("REQMOD result in RESPMOD transaction", 0))
  }
  if self.verb != Options && response.body_kind == OptionsBody {
    return Err(Malformed("OPTIONS body in adaptation transaction", 0))
  }
  if self.verb == Reqmod && response.response_headers is Some(http) {
    // Section 4.8.2 permits satisfying a request only with an HTTP error.
    let line = text(http).unwrap().split("\r\n").to_array()[0].to_owned()
    let parts = line.split(" ").to_array()
    match decimal(parts[1].to_owned()) {
      Some(code) if code >= 400 && code <= 599 => ()
      _ => return Err(Malformed("REQMOD satisfaction requires HTTP error", 0))
    }
  }
  if self.verb == Options &&
    (
      response.request_headers is Some(_) ||
      response.response_headers is Some(_) ||
      (response.body_kind != NoBody && response.body_kind != OptionsBody)
    ) {
    return Err(Malformed("invalid OPTIONS response layout", 0))
  }
  self.remaining = b""
  if self.verb == Options && status == 200 {
    match capabilities(response) {
      Ok(_) => ()
      Err(e) => return Err(e)
    }
  }
  self.phase = Done
  if status == 204 {
    Ok(Unchanged)
  } else if status == 200 {
    Ok(Adapted(response))
  } else {
    Ok(Rejected(status, reason))
  }
}

///|
pub fn ClientSession::receive(
  self : ClientSession,
  bytes : Bytes,
) -> Result[Array[Action], ProtocolError] {
  if self.phase == Ready || self.phase == Broken || self.phase == Done {
    return Err(Malformed("session cannot receive in this phase", 0))
  }
  let responses = match self.decoder.push(bytes) {
    Ok(items) => items
    Err(e) => {
      self.phase = Broken
      return Err(e)
    }
  }
  let actions : Array[Action] = []
  for response in responses {
    match self.handle(response) {
      Ok(action) => actions.push(action)
      Err(e) => {
        self.phase = Broken
        return Err(e)
      }
    }
  }
  if actions.is_empty() {
    actions.push(NeedInput)
  }
  if self.phase == Done && self.decoder.pending_bytes() > 0 {
    self.phase = Broken
    return Err(Malformed("bytes after final transaction response", 0))
  }
  Ok(actions)
}

///|
pub fn ClientSession::finish(
  self : ClientSession,
) -> Result[Unit, ProtocolError] {
  match self.decoder.finish() {
    Err(e) => return Err(e)
    Ok(_) => ()
  }
  if self.phase == Done {
    Ok(())
  } else {
    Err(Incomplete)
  }
}
