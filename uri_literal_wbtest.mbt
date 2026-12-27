///|
test "brackets contain IPv6 literals rather than arbitrary hostnames" {
  for
    host in ["::", "::1", "2001:db8::1", "1:2:3:4:5:6:7:8", "::ffff:192.0.2.1"] {
    assert_true(parse_uri("icap://[" + host + "]/s") is Ok(_), msg=host)
  }
  for
    host in [
      "example.com", ":::1", "1::2::3", "gg::1", "1:2:3", "1:2:3:4:5:6:7:8:9", "::ffff:999.1.1.1",
      "::ffff:01.2.3.4",
    ] {
    assert_true(parse_uri("icap://[" + host + "]/s") is Err(_), msg=host)
  }
  assert_true(parse_uri("icap://bad]/s") is Err(_))
}
