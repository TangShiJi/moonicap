///|
priv suberror WireError {
  WireError(ProtocolError)
}

///|
priv struct Reader {
  data : Bytes
  mut pos : Int32
  bounds : Limits
}

///|
fn Reader::fail(self : Reader, why : String) -> Unit raise WireError {
  raise WireError(Malformed(why, self.pos))
}

///|
fn Reader::require(self : Reader, count : Int32) -> Unit raise WireError {
  if count < 0 {
    self.fail("negative length")
  }
  if count > self.data.length() - self.pos {
    raise WireError(Incomplete)
  }
}

///|
fn Reader::take(self : Reader, count : Int32) -> Bytes raise WireError {
  self.require(count)
  let result = bytes_slice(self.data, self.pos, self.pos + count)
  self.pos += count
  result
}

///|
fn Reader::line(self : Reader) -> String raise WireError {
  let start = self.pos
  while self.pos < self.data.length() {
    let b = self.data[self.pos]
    if self.pos - start > self.bounds.max_head {
      raise WireError(LimitExceeded("line length"))
    }
    if b == b'\n' {
      self.fail("bare LF; CRLF required")
    }
    if b == b'\r' {
      self.require(2)
      if self.data[self.pos + 1] != b'\n' {
        self.fail("CR must be followed by LF")
      }
      self.pos += 2
      return match text(bytes_slice(self.data, start, self.pos - 2)) {
        Some(value) => value
        None => {
          self.fail("invalid UTF-8 header")
          ""
        }
      }
    }
    self.pos += 1
  }
  raise WireError(Incomplete)
}

///|
fn Reader::fields(self : Reader) -> Array[(String, String)] raise WireError {
  let result : Array[(String, String)] = []
  let start = self.pos
  while true {
    let line = self.line()
    if self.pos - start > self.bounds.max_head {
      raise WireError(LimitExceeded("header block"))
    }
    if line.is_empty() {
      break
    }
    if line.has_prefix(" ") || line.has_prefix("\t") {
      if result.is_empty() {
        self.fail("fold without previous header")
      }
      let (name, value) = result[result.length() - 1]
      let continuation = line.trim().to_owned()
      if !safe_value(continuation) {
        self.fail("invalid folded value")
      }
      result[result.length() - 1] = (name, value + " " + continuation)
      continue
    }
    if result.length() >= self.bounds.max_headers {
      raise WireError(LimitExceeded("header count"))
    }
    let chars = line.to_array()
    let mut colon = -1
    for i = 0; i < chars.length(); i = i + 1 {
      if chars[i] == ':' {
        colon = i
        break
      }
    }
    if colon <= 0 {
      self.fail("header missing colon")
    }
    let name = String::from_array(chars[:colon].to_owned())
    let value = String::from_array(chars[colon + 1:].to_owned())
      .trim()
      .to_owned()
    if !token(name) || !safe_value(value) {
      self.fail("invalid header name or value")
    }
    result.push((name, value))
  }
  result
}

///|
fn hexadecimal(value : String) -> Int32? {
  if value.is_empty() {
    return None
  }
  let mut n = 0
  for c in value.to_array() {
    let digit = if c >= '0' && c <= '9' {
      c.to_int() - 48
    } else if c >= 'a' && c <= 'f' {
      c.to_int() - 87
    } else if c >= 'A' && c <= 'F' {
      c.to_int() - 55
    } else {
      return None
    }
    if n > (2147483647 - digit) / 16 {
      return None
    }
    n = n * 16 + digit
  }
  Some(n)
}

///|
fn Reader::chunks(
  self : Reader,
) -> (Bytes, Bool, Array[(String, String)]) raise WireError {
  let output : Array[Byte] = []
  while true {
    let line = self.line()
    let parts = match chunk_parts(line) {
      Some(items) => items
      None => {
        self.fail("unterminated quoted chunk extension")
        []
      }
    }
    let count = match hexadecimal(parts[0]) {
      Some(n) => n
      None => {
        self.fail("invalid chunk length")
        0
      }
    }
    let mut ieof = false
    for i = 1; i < parts.length(); i = i + 1 {
      let ext = parts[i].trim().to_owned()
      if ext == "ieof" {
        ieof = true
      } else if !valid_extension(ext) {
        self.fail("invalid chunk extension")
      }
    }
    if count == 0 {
      return (Bytes::from_array(output), ieof, self.fields())
    }
    if ieof {
      self.fail("ieof only allowed on terminal chunk")
    }
    if count > self.bounds.max_chunk {
      raise WireError(LimitExceeded("chunk length"))
    }
    if count > self.bounds.max_body - output.length() {
      raise WireError(LimitExceeded("body length"))
    }
    append_bytes(output, self.take(count))
    if self.take(2) != b"\r\n" {
      self.fail("chunk data missing CRLF")
    }
  }
  raise WireError(Incomplete)
}

///|
fn Reader::start_line(self : Reader) -> StartLine raise WireError {
  let line = self.line()
  let parts = line.split(" ").map(s => s.to_owned()).to_array()
  if parts.length() < 3 {
    self.fail("invalid start line")
  }
  if parts[0] == "ICAP/1.0" {
    let status = match decimal(parts[1]) {
      Some(n) => n
      None => {
        self.fail("invalid status")
        0
      }
    }
    if parts[1].length() != 3 || status < 100 || status > 599 {
      self.fail("invalid status range")
    }
    let phrase = parts[2:].to_owned().join(" ")
    if !safe_value(phrase) {
      self.fail("invalid reason phrase")
    }
    Response(status, phrase)
  } else {
    if parts.length() != 3 || parts[2] != "ICAP/1.0" {
      self.fail("invalid ICAP request line")
    }
    let verb = match parse_method(parts[0]) {
      Some(m) => m
      None => {
        self.fail("unknown ICAP verb")
        Options
      }
    }
    if parse_uri(parts[1]) is Err(_) {
      self.fail("invalid service URI")
    }
    Request(verb, parts[1])
  }
}

///|
fn Reader::http_headers(
  self : Reader,
  length : Int32,
  response : Bool,
) -> Bytes raise WireError {
  if length > self.bounds.max_head {
    raise WireError(LimitExceeded("encapsulated HTTP headers"))
  }
  let value = self.take(length)
  let nested : Reader = { data: value, pos: 0, bounds: self.bounds, }
  let line = nested.line() catch {
    WireError(Incomplete) => {
      self.fail("HTTP section ends before start line CRLF")
      ""
    }
    WireError(e) => raise WireError(e)
  }
  if response {
    if !line.has_prefix("HTTP/") {
      self.fail("expected HTTP response headers")
    }
  } else if !line.contains(" HTTP/") {
    self.fail("expected HTTP request headers")
  }
  let fields = nested.fields() catch {
    WireError(Incomplete) => {
      self.fail("HTTP section ends before blank line")
      []
    }
    WireError(e) => raise WireError(e)
  }
  for (name, _) in fields {
    if [
        "connection", "keep-alive", "proxy-connection", "transfer-encoding", "te",
        "trailer", "upgrade", "proxy-authenticate", "proxy-authorization",
      ].contains(name.to_lower()) {
      self.fail("hop-by-hop or proxy credentials in encapsulated HTTP headers")
    }
  }
  if nested.pos != value.length() {
    self.fail("encapsulation offset does not match HTTP header end")
  }
  value
}

///|
fn Reader::read_message(self : Reader) -> Decoded raise WireError {
  let start = self.start_line()
  let headers = self.fields()
  let mut framing = 0
  for (name, _) in headers {
    if name.to_lower() == "encapsulated" {
      framing += 1
    }
    if name.to_lower() == "transfer-encoding" ||
      name.to_lower() == "content-length" {
      self.fail("ICAP uses Encapsulated, not HTTP transfer framing")
    }
  }
  if framing > 1 {
    self.fail("duplicate Encapsulated header")
  }
  if start is Request(_, _) && header(headers, "Host") is None {
    self.fail("request requires Host")
  }
  let layout = match header(headers, "Encapsulated") {
    Some(value) => value
    None =>
      match start {
        Request(Options, _) | Response(100, _) | Response(204, _) =>
          "null-body=0"
        Response(status, _) if status >= 400 => "null-body=0"
        _ => {
          self.fail("missing Encapsulated header")
          ""
        }
      }
  }
  let entities = layout.split(",").map(s => s.trim().to_owned()).to_array()
  let sections : Array[(String, Int32)] = []
  for entity in entities {
    let pair = entity.split("=").map(s => s.trim().to_owned()).to_array()
    if pair.length() != 2 {
      self.fail("invalid Encapsulated entry")
    }
    let offset = match decimal(pair[1]) {
      Some(n) => n
      None => {
        self.fail("invalid offset")
        0
      }
    }
    if !["req-hdr", "res-hdr", "req-body", "res-body", "opt-body", "null-body"].contains(
        pair[0],
      ) {
      self.fail("unknown encapsulated section")
    }
    if sections.any(s => s.0 == pair[0]) {
      self.fail("duplicate encapsulated section")
    }
    if sections.is_empty() && offset != 0 {
      self.fail("first encapsulated offset must be zero")
    }
    if !sections.is_empty() && offset <= sections[sections.length() - 1].1 {
      self.fail("offsets must increase")
    }
    sections.push((pair[0], offset))
  }
  let mut request_headers : Bytes? = None
  let mut response_headers : Bytes? = None
  let mut body_kind = NoBody
  let mut body = b""
  let mut ieof = false
  let mut trailers : Array[(String, String)] = []
  let base = self.pos
  for i = 0; i < sections.length(); i = i + 1 {
    let (kind, offset) = sections[i]
    if self.pos - base != offset {
      self.fail("encapsulated offset mismatch")
    }
    match kind {
      "req-hdr" | "res-hdr" => {
        if kind == "req-hdr" && response_headers is Some(_) {
          self.fail("request headers must precede response headers")
        }
        if i + 1 == sections.length() {
          self.fail("headers require a terminal body section")
        }
        let value = self.http_headers(
          sections[i + 1].1 - offset,
          kind == "res-hdr",
        )
        if kind == "req-hdr" {
          request_headers = Some(value)
        } else {
          response_headers = Some(value)
        }
      }
      _ => {
        if i + 1 != sections.length() {
          self.fail("body must be last")
        }
        if kind != "null-body" {
          body_kind = match kind {
            "req-body" => RequestBody
            "res-body" => ResponseBody
            _ => OptionsBody
          }
          let (payload, finished, fields) = self.chunks()
          body = payload
          ieof = finished
          trailers = fields
        }
      }
    }
  }
  let result : Message = {
    start,
    headers,
    request_headers,
    response_headers,
    body_kind,
    body,
    ieof,
    trailers,
  }
  match validate_message(result) {
    Ok(_) => ()
    Err(e) => raise WireError(e)
  }
  { message: result, consumed: self.pos, }
}

///|
pub fn decode(
  input : Bytes,
  bounds~ : Limits = limits(),
) -> Result[Decoded, ProtocolError] {
  if bounds.max_head < 1 ||
    bounds.max_body < 0 ||
    bounds.max_headers < 1 ||
    bounds.max_chunk < 1 {
    return Err(LimitExceeded("invalid limits"))
  }
  let reader : Reader = { data: input, pos: 0, bounds, }
  try reader.read_message() catch {
    WireError(e) => Err(e)
  } noraise {
    decoded => Ok(decoded)
  }
}
