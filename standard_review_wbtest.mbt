///|
test "RFC 3507 allows advertised extension methods alongside core methods" {
  let response = message(Response(200, "OK"), headers=[
    ("Methods", "REQMOD, X-CUSTOM"),
    ("ISTag", "\"v1\""),
  ])
  assert_true(capabilities(response) is Ok(_))
  let caps = capabilities(response).unwrap()
  assert_eq(caps.methods, [Reqmod])
  assert_eq(caps.extension_methods, ["X-CUSTOM"])
  let unsupported = capabilities(
    message(Response(200, "OK"), headers=[
      ("Methods", "X-CUSTOM"),
      ("ISTag", "\"v1\""),
    ]),
  ).unwrap()
  assert_eq(unsupported.methods, [])
  assert_eq(unsupported.extension_methods, ["X-CUSTOM"])
}

///|
test "transfer extensions match consistently independent of case" {
  let caps = capabilities(
    message(Response(200, "OK"), headers=[
      ("Methods", "REQMOD"),
      ("ISTag", "\"v1\""),
      ("Transfer-Ignore", "JPG"),
      ("Transfer-Complete", "*"),
    ]),
  ).unwrap()
  assert_eq(caps.transfer_mode("jpg"), "ignore")
  assert_eq(caps.transfer_mode("JPG"), "ignore")
  assert_eq(caps.transfer_mode("png"), "complete")
}

///|
test "adaptation transactions reject OPTIONS body even with a valid ISTag" {
  for verb in [Reqmod, Respmod] {
    let session = new_session(
      message(Request(verb, "icap://a/s"), headers=[("Host", "a")]),
    ).unwrap()
    ignore(session.start().unwrap())
    assert_true(
      session.receive(
        b"ICAP/1.0 200 OK\r\nISTag: \"v1\"\r\nEncapsulated: opt-body=0\r\n\r\n0\r\n\r\n",
      )
      is Err(_),
    )
    assert_eq(session.phase(), Broken)
  }
}

///|
test "REQMOD may satisfy with HTTP error but cannot invent an HTTP success response" {
  for
    (http, allowed) in [
      (b"HTTP/1.1 403 Forbidden\r\n\r\n", true),
      (b"HTTP/1.1 200 OK\r\n\r\n", false),
    ] {
    let reply = message(
      Response(200, "OK"),
      headers=[("ISTag", "\"v1\"")],
      response_headers=Some(http),
    )
    let session = new_session(
      message(Request(Reqmod, "icap://a/s"), headers=[("Host", "a")]),
    ).unwrap()
    ignore(session.start().unwrap())
    assert_eq(session.receive(encode(reply).unwrap()) is Ok(_), allowed)
  }
}

///|
test "Preview initial emission respects a small configured chunk size" {
  let session = new_session(
    message(
      Request(Reqmod, "icap://a/s"),
      headers=[("Host", "a")],
      body_kind=RequestBody,
      body=b"abcdef",
    ),
    preview=Some(3),
    bounds=limits(max_chunk=2),
  ).unwrap()
  assert_true(session.start() is Ok(_))
}

///|
test "ICAP URI empty port denotes default port per RFC 3507 section 4.2" {
  assert_true(parse_uri("icap://a:/s") is Ok(uri) && uri.port == 1344)
  assert_true(parse_uri("icap://[::1]:/s") is Ok(uri) && uri.port == 1344)
  assert_true(parse_uri("ICAP://a/s") is Ok(_))
}

///|
test "HTTP preparation rejects invalid start lines and malformed Connection tokens" {
  assert_true(prepare_http("GET / HTTP/garbage", []) is Err(_))
  assert_true(
    prepare_http("GET / HTTP/1.1", [("Connection", "X Secret")]) is Err(_),
  )
  assert_true(
    prepare_http("GET / HTTP/1.1", [
      ("Connection", ", X-Secret,,"),
      ("X-Secret", "private"),
    ])
    is Ok(_),
  )
}

///|
test "public chunk writer rejects forbidden framing trailers" {
  assert_true(encode_chunks(b"x", trailers=[("Content-Length", "2")]) is Err(_))
  assert_true(encode_chunks(b"x", trailers=[("X-Checksum", "value")]) is Ok(_))
}
