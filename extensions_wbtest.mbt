///|
test "quoted chunk extensions preserve semicolons and reject malformed values" {
  let head = b"ICAP/1.0 200 OK\r\nEncapsulated: res-body=0\r\n\r\n"
  for
    (spec, valid) in [
      ("1; ext=\"a;b\"", true),
      ("1; ext=token", true),
      ("1; bad name=x", false),
      ("1; ext=\"unterminated", false),
      ("1; ext=\"a\"b\"", false),
      ("1; =empty", false),
    ] {
    let wire : Array[Byte] = []
    append_bytes(wire, head)
    append_bytes(wire, raw(spec + "\r\nx\r\n0\r\n\r\n"))
    assert_eq(decode(Bytes::from_array(wire)) is Ok(_), valid, msg=spec)
  }
}

///|
test "single byte mutations of valid wire never trap or overconsume" {
  let message = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    request_headers=Some(b"POST / HTTP/1.1\r\nHost: a\r\n\r\n"),
    body_kind=RequestBody,
    body=b"\x00\xffdata",
  )
  let wire = encode(message).unwrap()
  for offset = 0; offset < wire.length(); offset = offset + 1 {
    let mutation : Array[Byte] = []
    for i = 0; i < wire.length(); i = i + 1 {
      mutation.push(
        if i == offset {
          (wire[i].to_int() ^ 127).to_byte()
        } else {
          wire[i]
        },
      )
    }
    match decode(Bytes::from_array(mutation)) {
      Ok(value) => assert_true(value.consumed <= wire.length())
      Err(_) => ()
    }
  }
}
