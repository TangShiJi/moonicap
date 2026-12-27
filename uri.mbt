///|
#derive(Debug, Eq)
pub(all) struct ServiceUri {
  authority : String
  host : String
  port : Int32
  resource : String
}

///|
fn valid_ipv6_literal(value : String) -> Bool {
  let halves = value.split("::").map(s => s.to_owned()).to_array()
  if halves.length() > 2 {
    return false
  }
  let mut units = 0
  let parts = value.split(":").map(s => s.to_owned()).to_array()
  for i = 0; i < parts.length(); i = i + 1 {
    let part = parts[i]
    if part.is_empty() {
      continue
    }
    if part.contains(".") {
      if i != parts.length() - 1 {
        return false
      }
      let octets = part.split(".").map(s => s.to_owned()).to_array()
      if octets.length() != 4 {
        return false
      }
      for octet in octets {
        if octet.length() > 1 && octet.has_prefix("0") {
          return false
        }
        match decimal(octet) {
          Some(n) if n <= 255 => ()
          _ => return false
        }
      }
      units += 2
    } else {
      if part.length() > 4 || hexadecimal(part) is None {
        return false
      }
      units += 1
    }
  }
  if halves.length() == 2 {
    !value.contains(":::") && units < 8
  } else {
    !value.has_prefix(":") && !value.has_suffix(":") && units == 8
  }
}

///|
pub fn parse_uri(uri : String) -> Result[ServiceUri, ProtocolError] {
  if !uri.to_lower().has_prefix("icap://") || !safe_value(uri) {
    return Err(Malformed("expected icap:// URI", 0))
  }
  let chars = uri.to_array()
  for i = 0; i < chars.length(); i = i + 1 {
    let c = chars[i]
    if c == '%' {
      if i + 2 >= chars.length() ||
        hexadecimal(String::from_array(chars[i + 1:i + 3].to_owned())) is None {
        return Err(Malformed("malformed URI escape", i))
      }
    } else if !(c >= 'a' && c <= 'z') &&
      !(c >= 'A' && c <= 'Z') &&
      !(c >= '0' && c <= '9') &&
      !";/?:@&=+$,-_.!~*'()[]".contains(c.to_string()) {
      return Err(Malformed("character must be URI-escaped", i))
    }
  }
  for c in chars {
    if c.to_int() <= 32 || c.to_int() > 126 || c == '#' {
      return Err(Malformed("invalid URI character", 0))
    }
  }
  let mut slash = chars.length()
  for i = 7; i < chars.length(); i = i + 1 {
    if chars[i] == '/' || chars[i] == '?' {
      slash = i
      break
    }
  }
  let authority = String::from_array(chars[7:slash].to_owned())
  if authority.is_empty() || authority.contains("@") {
    return Err(Malformed("invalid authority", 7))
  }
  let resource = if slash < chars.length() {
    String::from_array(chars[slash:].to_owned())
  } else {
    "/"
  }
  let mut host = authority
  let mut port = 1344
  if authority.has_prefix("[") {
    let a = authority.to_array()
    let mut closing = -1
    for i = 1; i < a.length(); i = i + 1 {
      if a[i] == ']' {
        closing = i
        break
      }
    }
    if closing <= 1 {
      return Err(Malformed("invalid bracketed host", 7))
    }
    host = String::from_array(a[1:closing].to_owned())
    if !valid_ipv6_literal(host) {
      return Err(Malformed("invalid IPv6 address literal", 7))
    }
    if closing + 1 < a.length() {
      if a[closing + 1] != ':' {
        return Err(Malformed("invalid host port separator", 7))
      }
      let port_text = String::from_array(a[closing + 2:].to_owned())
      match
        (if port_text.is_empty() { Some(1344) } else { decimal(port_text) }) {
        Some(n) => port = n
        None => return Err(Malformed("invalid port", 7))
      }
    }
  } else {
    let parts = authority.split(":").map(s => s.to_owned()).to_array()
    if parts.length() > 2 || parts[0].is_empty() {
      return Err(Malformed("IPv6 requires brackets", 7))
    }
    host = parts[0]
    if host.contains("[") || host.contains("]") {
      return Err(Malformed("invalid host brackets", 7))
    }
    if parts.length() == 2 {
      match (if parts[1].is_empty() { Some(1344) } else { decimal(parts[1]) }) {
        Some(n) => port = n
        None => return Err(Malformed("invalid port", 7))
      }
    }
  }
  if port < 1 || port > 65535 {
    return Err(Malformed("port outside 1..65535", 7))
  }
  Ok({ authority, host, port, resource, })
}
