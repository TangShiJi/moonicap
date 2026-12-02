///|
// Delimiters inside quoted values are data, not extension separators.
fn chunk_parts(line : String) -> Array[String]? {
  let result : Array[String] = []
  let current : Array[Char] = []
  let mut quoted = false
  let mut escaped = false
  for c in line.to_array() {
    if escaped {
      current.push(c)
      escaped = false
      continue
    }
    if c == '\\' && quoted {
      current.push(c)
      escaped = true
      continue
    }
    if c == '"' {
      quoted = !quoted
      current.push(c)
      continue
    }
    if c == ';' && !quoted {
      result.push(String::from_array(current))
      current.clear()
      continue
    }
    current.push(c)
  }
  if quoted || escaped {
    return None
  }
  result.push(String::from_array(current))
  Some(result)
}

///|
fn valid_extension(value : String) -> Bool {
  let chars = value.to_array()
  let mut equal = chars.length()
  for i = 0; i < chars.length(); i = i + 1 {
    if chars[i] == '=' {
      equal = i
      break
    }
  }
  let name = String::from_array(chars[:equal].to_owned())
  if !token(name) {
    return false
  }
  if equal == chars.length() {
    return true
  }
  let content = String::from_array(chars[equal + 1:].to_owned())
  if token(content) {
    return true
  }
  if !content.has_prefix("\"") ||
    !content.has_suffix("\"") ||
    content.length() < 2 {
    return false
  }
  let cs = content.to_array()
  let mut escape = false
  for i = 1; i + 1 < cs.length(); i = i + 1 {
    let c = cs[i]
    if !safe_value(c.to_string()) {
      return false
    }
    if escape {
      escape = false
      continue
    }
    if c == '\\' {
      escape = true
      continue
    }
    if c == '"' {
      return false
    }
  }
  !escape
}
