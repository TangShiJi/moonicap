///|
test "control characters cannot be normalized into valid header values" {
  for suffix in ["\u{000b}", "\u{000c}", "\u{0085}"] {
    // Only SP/HT are whitespace. Latin-1 NEL is data, not trimming syntax.
    let wire = raw(
      "OPTIONS icap://a/s ICAP/1.0\r\nHost: a" + suffix + "\r\n\r\n",
    )
    if suffix == "\u{0085}" {
      assert_eq(
        header(decode(wire).unwrap().message.headers, "Host"),
        Some("a" + suffix),
      )
    } else {
      assert_true(decode(wire) is Err(Malformed(_, _)))
    }
  }
}

///|
test "encapsulated HTTP start lines must be valid request and status lines" {
  for
    start in [
      "GET  / HTTP/1.1", "GET / HTTP/garbage", "HTTP/1.1 xyz OK", "HTTP/1.1 999 Bad",
    ] {
    let response = start.has_prefix("HTTP/")
    let part = raw(start + "\r\n\r\n")
    let value = if response {
      message(Response(200, "OK"), response_headers=Some(part))
    } else {
      message(
        Request(Reqmod, "icap://a/s"),
        headers=[("Host", "a")],
        request_headers=Some(part),
      )
    }
    assert_true(encode(value) is Err(_), msg=start)
  }
}

///|
test "quoted ISTag admits empty string and enforces syntax and 32 octet maximum" {
  for tag in ["\"\"", "\"v1\"", "\"a\\\"b\""] {
    assert_true(
      capabilities(
        message(Response(200, "OK"), headers=[
          ("Methods", "REQMOD"),
          ("ISTag", tag),
        ]),
      )
      is Ok(_),
      msg=tag,
    )
  }
  for tag in ["\"a\"b\"", "\"123456789012345678901234567890123\""] {
    assert_true(
      capabilities(
        message(Response(200, "OK"), headers=[
          ("Methods", "REQMOD"),
          ("ISTag", tag),
        ]),
      )
      is Err(_),
      msg=tag,
    )
  }
}

///|
test "list valued headers combine repeated fields without silently losing capabilities" {
  let caps = capabilities(
    message(Response(200, "OK"), headers=[
      ("Methods", "REQMOD"),
      ("methods", "RESPMOD"),
      ("ISTag", "\"v1\""),
    ]),
  ).unwrap()
  assert_eq(caps.methods, [Reqmod, Respmod])
}

///|
test "final transaction result cannot hide a trailing incomplete response" {
  let request = message(Request(Reqmod, "icap://a/s"), headers=[("Host", "a")])
  let session = new_session(request).unwrap()
  ignore(session.start().unwrap())
  assert_true(
    session.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\nI")
    is Err(Malformed(_, _)),
  )
  assert_eq(session.phase(), Broken)
}
