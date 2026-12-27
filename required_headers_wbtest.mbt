///|
test "mandatory header mode rejects omissions while tolerant decoding remains explicit" {
  for
    wire in [
      b"OPTIONS icap://a/s ICAP/1.0\r\nHost: a\r\n\r\n", b"ICAP/1.0 100 Continue\r\n\r\n",
      b"ICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\n", b"ICAP/1.0 503 Busy\r\nEncapsulated: null-body=0\r\n\r\n",
    ] {
    assert_true(decode(wire) is Ok(_))
    assert_true(decode_required_headers(wire) is Err(Malformed(_, _)))
  }
}

///|
test "mandatory header mode accepts valid binary responses and reports consumed boundary" {
  let wire = b"ICAP/1.0 200 OK\r\nISTag: \"v1\"\r\nEncapsulated: res-body=0\r\n\r\n3\r\n\x00\xffx\r\n0\r\n\r\n"
  let decoded = decode_required_headers(wire).unwrap()
  assert_eq(decoded.message.body, b"\x00\xffx")
  assert_eq(decoded.consumed, wire.length())
  for n = 0; n < wire.length(); n = n + 1 {
    assert_true(decode_required_headers(bytes_slice(wire, 0, n)) is Err(_))
  }
}
