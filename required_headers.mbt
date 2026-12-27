///|
/// Decode one message and additionally enforce the mandatory Encapsulated and
/// response ISTag headers from RFC 3507 sections 4.4.1 and 4.7.
/// This does not replace ClientSession's method-specific transaction checks.
pub fn decode_required_headers(
  input : Bytes,
  bounds~ : Limits = limits(),
) -> Result[Decoded, ProtocolError] {
  let decoded = match decode(input, bounds~) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  if header(decoded.message.headers, "Encapsulated") is None {
    return Err(Malformed("required Encapsulated header missing", 0))
  }
  if decoded.message.start is Response(_, _) &&
    header(decoded.message.headers, "ISTag") is None {
    return Err(Malformed("required ISTag header missing", 0))
  }
  Ok(decoded)
}
