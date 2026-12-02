///|
fn main raise {
  let response = @icap.message(Response(200, "OK"), headers=[
    ("Methods", "REQMOD, RESPMOD"),
    ("ISTag", "\"service-v1\""),
    ("Preview", "1024"),
    ("Options-TTL", "60"),
    ("Transfer-Preview", "*"),
    ("Transfer-Ignore", "png"),
  ])
  let caps = @icap.capabilities(response).unwrap()
  assert_eq(caps.methods.length(), 2)
  assert_eq(caps.transfer_mode("pdf"), "preview")
  assert_eq(caps.transfer_mode("png"), "ignore")
  assert_false(caps.expired(0L, 59L))
  assert_true(caps.expired(0L, 60L))
  println("service capability selection and expiry passed")
}
