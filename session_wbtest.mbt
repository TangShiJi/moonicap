///|
test "preview continuation transmits only unsent suffix" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcdef",
  )
  let session = new_session(request, preview=Some(3)).unwrap()
  let sent = decode(session.start().unwrap()).unwrap().message
  assert_eq(sent.body, b"abc")
  assert_false(sent.ieof)
  assert_eq(session.phase(), PreviewWait)
  let action = session.receive(b"ICAP/1.0 100 Continue\r\n\r\n").unwrap()
  assert_eq(action, [Send(b"3\r\ndef\r\n0\r\n\r\n")])
  assert_eq(session.phase(), FinalWait)
  assert_eq(
    session.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"abc\"\r\n\r\n"),
    Ok([Unchanged]),
  )
  assert_eq(session.finish(), Ok(()))
  assert_true(session.receive(b"") is Err(_))
}

///|
test "ieof preview forbids continuation and poisons invalid session" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"a",
  )
  let session = new_session(request, preview=Some(10)).unwrap()
  assert_true(decode(session.start().unwrap()).unwrap().message.ieof)
  assert_true(
    session.receive(b"ICAP/1.0 100 Continue\r\n\r\n") is Err(Malformed(_, _)),
  )
  assert_eq(session.phase(), Broken)
}

///|
test "zero preview early 204 and unadvertised 204" {
  let request = message(
    Request(Respmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=ResponseBody,
    body=b"abcd",
  )
  let preview = new_session(request, preview=Some(0), allow_204=false).unwrap()
  assert_eq(decode(preview.start().unwrap()).unwrap().message.body, b"")
  assert_eq(
    preview.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"abc\"\r\n\r\n"),
    Ok([Unchanged]),
  )
  let full = new_session(request, allow_204=false).unwrap()
  ignore(full.start().unwrap())
  assert_true(
    full.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"abc\"\r\n\r\n") is Err(_),
  )
}

///|
test "decoder accepts every split and rejects incomplete close" {
  let wire = b"ICAP/1.0 204 No Content\r\nISTag: \"abc\"\r\n\r\n"
  for split = 0; split <= wire.length(); split = split + 1 {
    let decoder = new_decoder()
    let first = decoder.push(bytes_slice(wire, 0, split)).unwrap()
    let last = decoder.push(bytes_slice(wire, split, wire.length())).unwrap()
    assert_eq(first.length() + last.length(), 1)
    assert_eq(decoder.finish(), Ok(()))
  }
  let decoder = new_decoder()
  ignore(decoder.push(b"ICAP/1.0").unwrap())
  assert_eq(decoder.finish(), Err(Incomplete))
}
