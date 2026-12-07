///|
fn trim_ows(value : String) -> String {
  let chars = value.to_array()
  let mut start = 0
  let mut end = chars.length()
  while start < end && (chars[start] == ' ' || chars[start] == '\t') {
    start += 1
  }
  while end > start && (chars[end - 1] == ' ' || chars[end - 1] == '\t') {
    end -= 1
  }
  String::from_array(chars[start:end].to_owned())
}

///|
fn valid_istag(tag : String) -> Bool {
  if !tag.has_prefix("\"") ||
    !tag.has_suffix("\"") ||
    tag.length() < 2 ||
    !valid_extension("tag=" + tag) {
    return false
  }
  let chars = tag.to_array()
  let mut count = 0
  let mut escape = false
  for i = 1; i + 1 < chars.length(); i = i + 1 {
    if !escape && chars[i] == '\\' {
      escape = true
      continue
    }
    escape = false
    count += 1
  }
  count <= 32
}

///|
fn valid_http_start(line : String, response : Bool) -> Bool {
  if !safe_value(line) {
    return false
  }
  let parts = line.split(" ").map(s => s.to_owned()).to_array()
  if parts.length() < 3 {
    return false
  }
  let version = if response { parts[0] } else { parts[2] }
  if !version.has_prefix("HTTP/") {
    return false
  }
  let chars = version.to_array()
  let numbers = String::from_array(chars[5:].to_owned())
    .split(".")
    .map(s => s.to_owned())
    .to_array()
  if numbers.length() != 2 ||
    numbers[0].is_empty() ||
    numbers[1].is_empty() ||
    !numbers[0].to_array().all(c => c >= '0' && c <= '9') ||
    !numbers[1].to_array().all(c => c >= '0' && c <= '9') {
    return false
  }
  if response {
    parts[1].length() == 3 &&
    decimal(parts[1]) is Some(n) &&
    n >= 100 &&
    n <= 599
  } else {
    parts.length() == 3 &&
    token(parts[0]) &&
    !parts[1].is_empty() &&
    parts[1].to_array().all(c => c.to_int() > 32 && c.to_int() != 127)
  }
}
