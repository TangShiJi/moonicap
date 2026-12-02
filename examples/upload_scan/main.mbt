///|
fn main raise {
  let http = @icap.prepare_http("POST /upload HTTP/1.1", [
    ("Host", "files.example"),
    ("Content-Type", "application/octet-stream"),
  ]).unwrap()
  let request = @icap.message(
    Request(Reqmod, "icap://scanner.example/scan"),
    headers=[("Host", "scanner.example")],
    request_headers=Some(http.http),
    body_kind=RequestBody,
    body=b"0123456789",
  )
  let client = @icap.new_session(request, preview=Some(4)).unwrap()
  let preview = @icap.decode(client.start().unwrap()).unwrap().message
  assert_eq(preview.body, b"0123")
  let continuation = client.receive(b"ICAP/1.0 100 Continue\r\n\r\n").unwrap()
  assert_eq(continuation, [Send(b"6\r\n456789\r\n0\r\n\r\n")])
  assert_eq(
    client.receive(b"ICAP/1.0 204 No Content\r\nISTag: \"scan-v1\"\r\n\r\n"),
    Ok([Unchanged]),
  )
  println(
    "upload preview/continue/no-change passed; a 204 is not an antivirus verdict",
  )
}
