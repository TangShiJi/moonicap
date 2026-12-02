///|
test "upload scanning host follows real preview action sequence" {
  let http = @moonicap.prepare_http("POST /files HTTP/1.1", [
    ("Host", "storage.example"),
  ]).unwrap()
  let request = @moonicap.message(
    Request(Reqmod, "icap://scanner.example/scan"),
    headers=[("Host", "scanner.example")],
    request_headers=Some(http.http),
    body_kind=RequestBody,
    body=b"file-content",
  )
  let session = @moonicap.new_session(request, preview=Some(4)).unwrap()
  assert_eq(
    @moonicap.decode(session.start().unwrap()).unwrap().message.body,
    b"file",
  )
  assert_eq(
    session.receive(b"ICAP/1.0 100 Continue\r\n\r\n"),
    Ok([Send(b"8\r\n-content\r\n0\r\n\r\n")]),
  )
  assert_eq(
    session.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"engine1\"\r\n\r\n"),
    Ok([Unchanged]),
  )
  assert_eq(session.finish(), Ok(()))
}

///|
test "response adaptation exposes modified bytes and service errors" {
  let request = @moonicap.message(
    Request(Respmod, "icap://proxy.example/modify"),
    headers=[("Host", "proxy.example")],
    body_kind=ResponseBody,
    body=b"old",
  )
  let session = @moonicap.new_session(request).unwrap()
  ignore(session.start().unwrap())
  let reply = @moonicap.message(
    Response(200, "OK"),
    headers=[("ISTag", "\"v1\"")],
    response_headers=Some(b"HTTP/1.1 200 OK\r\nContent-Length: 3\r\n\r\n"),
    body_kind=ResponseBody,
    body=b"new",
  )
  let result = session.receive(@moonicap.encode(reply).unwrap()).unwrap()
  assert_true(result[0] is Adapted(message) && message.body == b"new")
  let failed = @moonicap.new_session(request).unwrap()
  ignore(failed.start().unwrap())
  assert_eq(
    failed.receive(b"ICAP/1.0 503 Service Unavailable\r\n\r\n"),
    Ok([Rejected(503, "Service Unavailable")]),
  )
}

///|
test "context rejects wrong adaptation method and missing tags" {
  let request = @moonicap.message(Request(Respmod, "icap://a/modify"), headers=[
    ("Host", "a"),
  ])
  for
    response in [
      @moonicap.message(
        Response(200, "OK"),
        headers=[("ISTag", "\"v1\"")],
        body_kind=RequestBody,
        body=b"request-data",
      ),
      @moonicap.message(
        Response(200, "OK"),
        body_kind=ResponseBody,
        body=b"no-tag",
      ),
    ] {
    let session = @moonicap.new_session(request).unwrap()
    ignore(session.start().unwrap())
    assert_true(session.receive(@moonicap.encode(response).unwrap()) is Err(_))
    assert_eq(session.phase(), Broken)
  }
}

///|
test "connection decoder returns concatenated messages without conflating bodies" {
  let decoder = @moonicap.new_decoder()
  let result = decoder
    .push(
      b"ICAP/1.0 100 Continue\r\n\r\nICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\n",
    )
    .unwrap()
  assert_eq(result.length(), 2)
  assert_eq(result[0].start, Response(100, "Continue"))
  assert_eq(result[1].start, Response(204, "No Content"))
  assert_eq(decoder.pending_bytes(), 0)
}
