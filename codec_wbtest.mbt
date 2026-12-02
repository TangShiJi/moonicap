///|
test "OPTIONS and REQMOD binary body roundtrip" {
  let options = message(Request(Options, "icap://localhost/service"), headers=[
    ("Host", "localhost"),
  ])
  let wire = encode(options).unwrap()
  let decoded = decode(wire).unwrap()
  assert_eq(decoded.consumed, wire.length())
  assert_eq(decoded.message.start, options.start)
  let request = message(
    Request(Reqmod, "icap://localhost/service"),
    headers=[("Host", "localhost")],
    request_headers=Some(b"POST / HTTP/1.1\r\nHost: example.test\r\n\r\n"),
    body_kind=RequestBody,
    body=b"\x00\xffabc\r\n",
  )
  let encoded = encode(request, chunk_size=1).unwrap()
  let decoded = decode(encoded).unwrap()
  assert_eq(decoded.message.body, request.body)
  assert_eq(decoded.message.request_headers, request.request_headers)
  assert_eq(decoded.consumed, encoded.length())
  for n = 0; n < encoded.length(); n = n + 1 {
    assert_eq(
      decode(bytes_slice(encoded, 0, n)),
      Err(Incomplete),
      msg=n.to_string(),
    )
  }
}

///|
test "encapsulation and request framing reject ambiguity" {
  for
    wire in [
      b"REQMOD icap://a/b ICAP/1.0\r\nHost: a\r\nEncapsulated: req-body=1\r\n\r\n0\r\n\r\n",
      b"REQMOD icap://a/b ICAP/1.0\r\nHost: a\r\nEncapsulated: req-body=0\r\nEncapsulated: req-body=0\r\n\r\n0\r\n\r\n",
      b"REQMOD icap://a/b ICAP/1.0\r\nHost: a\r\nEncapsulated: req-body=0\r\nContent-Length: 1\r\n\r\n0\r\n\r\n",
      b"REQMOD icap://a/b ICAP/1.0\r\nHost: a\r\nEncapsulated: res-body=0\r\n\r\n0\r\n\r\n",
      b"ICAP/1.0 204 No Content\r\nEncapsulated: res-body=0\r\n\r\n1\r\nx\r\n0\r\n\r\n",
      b"OPTIONS icap://a/b ICAP/1.0\nHost: a\n\n",
    ] {
    assert_true(decode(wire) is Err(Malformed(_, _)))
  }
}

///|
test "preview wire and chunk limits" {
  let request = message(
    Request(Reqmod, "icap://localhost/scan"),
    headers=[("Host", "localhost"), ("Preview", "3")],
    body_kind=RequestBody,
    body=b"abc",
    ieof=true,
  )
  assert_true(decode(encode(request).unwrap()).unwrap().message.ieof)
  assert_true(
    encode(request, bounds=limits(max_body=2)) is Err(LimitExceeded(_)),
  )
  assert_true(
    decode(encode(request).unwrap(), bounds=limits(max_chunk=2))
    is Err(LimitExceeded(_)),
  )
  assert_true(
    decode(
      b"REQMOD icap://a/b ICAP/1.0\r\nHost: a\r\nEncapsulated: req-body=0\r\n\r\n1; ieof\r\nx\r\n0\r\n\r\n",
    )
    is Err(Malformed(_, _)),
  )
}

///|
test "absolute ICAP URI validates ports IPv6 and injection" {
  assert_eq(parse_uri("icap://[::1]:1345/scan").unwrap().host, "::1")
  assert_eq(parse_uri("icap://host/scan").unwrap().port, 1344)
  for
    uri in [
      "http://a/b", "icap:///b", "icap://a:0/b", "icap://a:65536/b", "icap://a/b\r\nHost: evil",
      "icap://a@b/c", "icap://a/%zz", "icap://a/b\\c",
    ] {
    assert_true(parse_uri(uri) is Err(_))
  }
}
