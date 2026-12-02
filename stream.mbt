///|
pub struct Decoder {
  mut buffer : Bytes
  bounds : Limits
  mut failed : Bool
}

///|
pub fn new_decoder(bounds~ : Limits = limits()) -> Decoder {
  { buffer: b"", bounds, failed: false, }
}

///|
pub fn Decoder::pending_bytes(self : Decoder) -> Int32 {
  self.buffer.length()
}

///|
pub fn Decoder::push(
  self : Decoder,
  input : Bytes,
) -> Result[Array[Message], ProtocolError] {
  if self.failed {
    return Err(Malformed("decoder is poisoned; create a new decoder", 0))
  }
  let cap = self.bounds.max_body.to_int64() * 8L +
    self.bounds.max_head.to_int64() * 4L +
    1024L
  if input.length().to_int64() + self.buffer.length().to_int64() > cap {
    self.failed = true
    return Err(LimitExceeded("buffered wire bytes"))
  }
  let combined : Array[Byte] = []
  append_bytes(combined, self.buffer)
  append_bytes(combined, input)
  self.buffer = Bytes::from_array(combined)
  let output : Array[Message] = []
  while !self.buffer.is_empty() {
    match decode(self.buffer, bounds=self.bounds) {
      Ok(decoded) => {
        output.push(decoded.message)
        self.buffer = bytes_slice(
          self.buffer,
          decoded.consumed,
          self.buffer.length(),
        )
      }
      Err(Incomplete) => break
      Err(e) => {
        self.failed = true
        return Err(e)
      }
    }
  }
  Ok(output)
}

///|
pub fn Decoder::finish(self : Decoder) -> Result[Unit, ProtocolError] {
  if self.failed {
    Err(Malformed("decoder is poisoned", 0))
  } else if !self.buffer.is_empty() {
    Err(Incomplete)
  } else {
    Ok(())
  }
}
