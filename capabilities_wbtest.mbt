///|
test "OPTIONS capabilities enforce methods tag policy and expiry" {
  let response = message(Response(200, "OK"), headers=[
    ("Methods", "RESPMOD"),
    ("ISTag", "\"version1\""),
    ("Preview", "1024"),
    ("Options-TTL", "60"),
    ("Transfer-Preview", "*"),
    ("Transfer-Ignore", "png, jpg"),
    ("Allow", "204"),
  ])
  let caps = capabilities(response).unwrap()
  assert_eq(caps.methods, [Respmod])
  assert_eq(caps.preview, Some(1024))
  assert_true(caps.allow_204)
  assert_eq(caps.transfer_mode("png"), "ignore")
  assert_eq(caps.transfer_mode("pdf"), "preview")
  assert_false(caps.expired(100L, 159L))
  assert_true(caps.expired(100L, 160L))
  for
    fields in [
      [],
      [("Methods", "OPTIONS"), ("ISTag", "\"x\"")],
      [("Methods", "REQMOD"), ("ISTag", "\"x\""), ("Preview", "-1")],
      [("Methods", "REQMOD"), ("ISTag", "\"x\""), ("Transfer-Ignore", "png")],
    ] {
    assert_true(
      capabilities(message(Response(200, "OK"), headers=fields)) is Err(_),
    )
  }
}

///|
test "HTTP adapter removes hop headers and forwards proxy credentials" {
  let prepared = prepare_http("POST / HTTP/1.1", [
    ("Host", "a"),
    ("Connection", "X-Private, keep-alive"),
    ("X-Private", "secret"),
    ("Transfer-Encoding", "chunked"),
    ("Content-Type", "application/octet-stream"),
    ("Proxy-Authorization", "Basic abc"),
  ]).unwrap()
  assert_eq(
    prepared.http,
    b"POST / HTTP/1.1\r\nHost: a\r\nContent-Type: application/octet-stream\r\n\r\n",
  )
  assert_eq(prepared.forwarded, [("Proxy-Authorization", "Basic abc")])
  assert_true(
    prepare_http("GET / HTTP/1.1", [("X", "value\r\nHost: injected")]) is Err(_),
  )
}
