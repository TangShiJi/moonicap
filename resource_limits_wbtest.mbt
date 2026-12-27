///|
test "Preview cannot hide an oversized original body from the session budget" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcdef",
  )
  for preview in [Some(0), Some(2), None] {
    assert_true(
      new_session(request, preview~, bounds=limits(max_body=5))
      is Err(LimitExceeded(_)),
    )
  }
}

///|
test "small configured chunk limit is respected on Preview continuation" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcdef",
  )
  let session = new_session(
    request,
    preview=Some(1),
    bounds=limits(max_body=6, max_chunk=2),
  ).unwrap()
  assert_eq(decode(session.start().unwrap()).unwrap().message.body, b"a")
  assert_eq(session.receive(b"ICAP/1.0 100 Continue\r\n\r\n").unwrap(), [
    Send(b"2\r\nbc\r\n2\r\nde\r\n1\r\nf\r\n0\r\n\r\n"),
  ])
}

///|
test "exact body budget is accepted and a continuation write error is propagated" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcdef",
  )
  let mut writes = 0
  let mut reads = 0
  let result = exchange(
    request,
    () => {
      reads += 1
      Ok(b"ICAP/1.0 100 Continue\r\n\r\n")
    },
    _ => {
      writes += 1
      if writes == 2 {
        Err(Malformed("host write failed", 0))
      } else {
        Ok(())
      }
    },
    preview=Some(1),
    bounds=limits(max_body=6, max_chunk=2),
  )
  assert_eq(result, Err(Malformed("host write failed", 0)))
  assert_eq(reads, 1)
  assert_eq(writes, 2)
}
