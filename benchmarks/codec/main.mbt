///|
fn main {
  let request = @icap.message(
    Request(Reqmod, "icap://a/scan"),
    headers=[("Host", "a")],
    request_headers=Some(b"POST /file HTTP/1.1\r\nHost: a\r\n\r\n"),
    body_kind=RequestBody,
    body=b"binary\x00\xffpayload",
  )
  let wire = @icap.encode(request).unwrap()
  let mut consumed = 0
  for _i = 0; _i < 100000; _i = _i + 1 {
    consumed += @icap.decode(wire).unwrap().consumed
  }
  println("decoded bytes=" + consumed.to_string())
}
