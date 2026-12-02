///|
fn main raise {
  let request = @icap.message(
    Request(Respmod, "icap://adapter.example/filter"),
    headers=[("Host", "adapter.example")],
    body_kind=ResponseBody,
    body=b"original",
  )
  let client = @icap.new_session(request).unwrap()
  ignore(client.start().unwrap())
  let result = @icap.message(
    Response(200, "OK"),
    headers=[("ISTag", "\"filter-v1\"")],
    response_headers=Some(
      b"HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\n\r\n",
    ),
    body_kind=ResponseBody,
    body=b"adapted",
  )
  let actions = client.receive(@icap.encode(result).unwrap()).unwrap()
  assert_true(actions[0] is Adapted(value) && value.body == b"adapted")
  println("proxy modified response passed")
}
