///|
test "OPTIONS Preview describes service capability not its optional body length" {
  let options = message(
    Response(200, "OK"),
    headers=[
      ("Methods", "REQMOD"),
      ("ISTag", "\"v1\""),
      ("Preview", "1024"),
      ("Opt-body-type", "text/plain"),
    ],
    body_kind=OptionsBody,
    body=b"policy",
  )
  assert_eq(decode(encode(options).unwrap()).unwrap().message.body, b"policy")
  assert_eq(capabilities(options).unwrap().preview, Some(1024))
}

///|
test "header octets preserve ISO-8859-1 and reject Unicode truncation" {
  let msg = message(Response(204, "No Content"), headers=[
    ("ISTag", "\"v1\""),
    ("X-Comment", "caf\u{e9}"),
  ])
  let wire = encode(msg).unwrap()
  assert_eq(
    header(decode(wire).unwrap().message.headers, "X-Comment"),
    Some("caf\u{e9}"),
  )
  assert_true(
    encode(message(Response(204, "OK"), headers=[("X-Comment", "中")]))
    is Err(_),
  )
}

///|
test "bad complete encapsulation offset is malformed rather than endlessly incomplete" {
  let wire = b"REQMOD icap://a/s ICAP/1.0\r\nHost: a\r\nEncapsulated: req-hdr=0, null-body=3\r\n\r\nGET"
  assert_true(decode(wire) is Err(Malformed(_, _)))
}

///|
test "ambiguous headers and encapsulated hop by hop headers rejected" {
  let headers = [("Host", "a"), ("host", "b")]
  assert_true(
    encode(message(Request(Options, "icap://a/s"), headers~)) is Err(_),
  )
  let value = message(
    Request(Reqmod, "icap://a/s"),
    headers=[("Host", "a")],
    request_headers=Some(b"GET / HTTP/1.1\r\nConnection: close\r\n\r\n"),
  )
  assert_true(encode(value) is Err(Malformed(_, _)))
}

///|
test "session retains trailers on full and continued bodies" {
  let request = message(
    Request(Reqmod, "icap://a/s"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcd",
    trailers=[("X-Checksum", "abc")],
  )
  let full = new_session(request).unwrap()
  assert_eq(
    decode(full.start().unwrap()).unwrap().message.trailers,
    request.trailers,
  )
  let preview = new_session(request, preview=Some(2)).unwrap()
  assert_eq(decode(preview.start().unwrap()).unwrap().message.trailers, [])
  assert_eq(
    preview.receive(b"ICAP/1.0 100 Continue\r\n\r\n"),
    Ok([Send(b"2\r\ncd\r\n0\r\nX-Checksum: abc\r\n\r\n")]),
  )
}

///|
test "bounded random inputs do not trap and poisoned decoders cannot resume" {
  for seed = 0; seed < 512; seed = seed + 1 {
    let bytes : Array[Byte] = []
    for i = 0; i < seed % 80; i = i + 1 {
      bytes.push(((seed * 17 + i * 71) % 256).to_byte())
    }
    ignore(
      decode(
        Bytes::from_array(bytes),
        bounds=limits(max_head=128, max_body=256, max_chunk=128),
      ),
    )
  }
  let decoder = new_decoder()
  assert_true(decoder.push(b"INVALID\r\n\r\n") is Err(_))
  assert_true(decoder.push(b"ICAP/1.0 204 No Content\r\n\r\n") is Err(_))
}
