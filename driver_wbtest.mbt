///|
test "host driver writes continuation and propagates IO failures without fail open" {
  let request = message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    body_kind=RequestBody,
    body=b"abcdefgh",
  )
  let reads = [
    b"ICAP/1.0 100 Continue\r\n\r\n", b"ICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\n",
  ]
  let sent : Array[Bytes] = []
  let result = exchange(
    request,
    () => Ok(reads.remove(0)),
    wire => {
      sent.push(wire)
      Ok(())
    },
    preview=Some(3),
  )
  assert_eq(result, Ok(Unchanged))
  assert_eq(sent.length(), 2)
  assert_eq(sent[1], b"5\r\ndefgh\r\n0\r\n\r\n")
  let failed = exchange(request, () => Err(LimitExceeded("host timeout")), _ => {
    Ok(())
  })
  assert_eq(failed, Err(LimitExceeded("host timeout")))
  let write_failure = exchange(
    request,
    () => abort("read must not follow failed write"),
    _ => Err(Malformed("connection closed", 0)),
  )
  assert_eq(write_failure, Err(Malformed("connection closed", 0)))
  assert_eq(exchange(request, () => Ok(b""), _ => Ok(())), Err(Incomplete))
}

///|
test "driver caps unproductive reads and capability parser accepts multiple methods" {
  let request = message(Request(Options, "icap://a/scan"), headers=[
    ("Host", "a"),
  ])
  assert_eq(
    exchange(request, () => Ok(b"I"), _ => Ok(()), max_reads=1),
    Err(LimitExceeded("transaction receive budget exceeded")),
  )
  let caps = capabilities(
    message(Response(200, "OK"), headers=[
      ("Methods", "REQMOD, RESPMOD"),
      ("ISTag", "\"v1\""),
    ]),
  ).unwrap()
  assert_eq(caps.methods, [Reqmod, Respmod])
}
