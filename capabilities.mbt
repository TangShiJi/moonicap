///|
pub(all) struct Capabilities {
  methods : Array[Method]
  extension_methods : Array[String]
  istag : String
  preview : Int32?
  max_connections : Int32?
  ttl : Int32?
  allow_204 : Bool
  transfer_preview : Array[String]
  transfer_ignore : Array[String]
  transfer_complete : Array[String]
}

///|
fn list_header(
  fields : Array[(String, String)],
  name : String,
) -> Array[String] {
  let values : Array[String] = []
  for (key, value) in fields {
    if key.to_lower() == name.to_lower() {
      values.append(
        value.split(",").map(s => trim_ows(s.to_owned())).to_array(),
      )
    }
  }
  values
}

///|
pub fn capabilities(response : Message) -> Result[Capabilities, ProtocolError] {
  match validate_message(response) {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  if !(response.start is Response(200, _)) {
    return Err(Malformed("OPTIONS requires successful response", 0))
  }
  if response.request_headers is Some(_) ||
    response.response_headers is Some(_) ||
    (response.body_kind != NoBody && response.body_kind != OptionsBody) {
    return Err(Malformed("invalid OPTIONS layout", 0))
  }
  let verbs = list_header(response.headers, "Methods")
  if verbs.is_empty() {
    return Err(Malformed("missing Methods", 0))
  }
  let methods : Array[Method] = []
  let extension_methods : Array[String] = []
  for name in verbs {
    let verb = match parse_method(name) {
      Some(Reqmod) => Reqmod
      Some(Respmod) => Respmod
      _ => {
        if name == "OPTIONS" || !token(name) {
          return Err(Malformed("invalid advertised method", 0))
        }
        if !extension_methods.contains(name) {
          extension_methods.push(name)
        }
        continue
      }
    }
    if methods.contains(verb) {
      continue
    }
    methods.push(verb)
  }
  let istag = match header(response.headers, "ISTag") {
    Some(tag) if valid_istag(tag) => tag
    _ => return Err(Malformed("missing or invalid ISTag", 0))
  }
  let numeric : Array[Int32?] = []
  for name in ["Preview", "Max-Connections", "Options-TTL"] {
    match header(response.headers, name) {
      None => numeric.push(None)
      Some(value) =>
        match decimal(value) {
          Some(n) => numeric.push(Some(n))
          None => return Err(Malformed("invalid " + name, 0))
        }
    }
  }
  if response.body_kind == OptionsBody &&
    header(response.headers, "Opt-body-type") is None {
    return Err(Malformed("opt-body requires Opt-body-type", 0))
  }
  let transfer_preview = list_header(response.headers, "Transfer-Preview")
  let transfer_ignore = list_header(response.headers, "Transfer-Ignore")
  let transfer_complete = list_header(response.headers, "Transfer-Complete")
  let seen : Array[String] = []
  let mut wildcard = 0
  for group in [transfer_preview, transfer_ignore, transfer_complete] {
    for extension in group {
      if extension.is_empty() || seen.contains(extension.to_lower()) {
        return Err(Malformed("duplicate or empty transfer extension", 0))
      }
      seen.push(extension.to_lower())
      if extension == "*" {
        wildcard += 1
      }
    }
  }
  if !seen.is_empty() && wildcard != 1 {
    return Err(Malformed("transfer policy needs exactly one wildcard", 0))
  }
  Ok({
    methods,
    extension_methods,
    istag,
    preview: numeric[0],
    max_connections: numeric[1],
    ttl: numeric[2],
    allow_204: list_header(response.headers, "Allow").contains("204"),
    transfer_preview,
    transfer_ignore,
    transfer_complete,
  })
}

///|
pub fn Capabilities::expired(
  self : Capabilities,
  fetched_at : Int64,
  now : Int64,
) -> Bool {
  if now < fetched_at {
    return true
  }
  match self.ttl {
    None => false
    Some(seconds) => now - fetched_at >= seconds.to_int64()
  }
}

///|
pub fn Capabilities::transfer_mode(
  self : Capabilities,
  extension : String,
) -> String {
  let extension = extension.to_lower()
  let mut fallback = "complete"
  for
    (name, group) in [
      ("preview", self.transfer_preview),
      ("ignore", self.transfer_ignore),
      ("complete", self.transfer_complete),
    ] {
    if group.any(value => value.to_lower() == extension) {
      return name
    }
    if group.contains("*") {
      fallback = name
    }
  }
  fallback
}
