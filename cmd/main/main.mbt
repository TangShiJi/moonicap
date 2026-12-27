///|
fn fail(error : @icap.ProtocolError) -> Unit {
  match error {
    Incomplete => {
      println("incomplete")
      @env.exit(3)
    }
    Malformed(why, offset) => {
      println("malformed at " + offset.to_string() + ": " + why)
      @env.exit(2)
    }
    LimitExceeded(why) => {
      println("limit: " + why)
      @env.exit(2)
    }
  }
}

///|
fn unbase(text : String) -> Bytes {
  @base64.decode(text[:]) catch {
    _ => {
      println("invalid base64")
      @env.exit(2)
      b""
    }
  }
}

///|
fn emit(result : Result[Bytes, @icap.ProtocolError]) -> Unit {
  match result {
    Ok(bytes) => println(@base64.encode(bytes[:]))
    Err(e) => fail(e)
  }
}

///|
fn[T] checked(result : Result[T, @icap.ProtocolError]) -> T {
  match result {
    Ok(value) => value
    Err(error) => {
      fail(error)
      abort("process exit failed")
    }
  }
}

///|
fn main {
  let args = @env.args()
  if args.length() < 2 {
    println(
      "MoonICAP: options URI | request METHOD URI BASE64 | preview METHOD URI BASE64 N | chunks BASE64 | decode/decode-required BASE64 | transaction METHOD URI BASE64 N_OR_DASH RX_BASE64",
    )
    @env.exit(2)
  }
  match args[1] {
    "--version" => println("MoonICAP 0.1.5")
    "options" if args.length() == 3 => {
      let service = checked(@icap.parse_uri(args[2]))
      emit(
        @icap.encode(
          @icap.message(Request(Options, args[2]), headers=[
            ("Host", service.authority),
            ("User-Agent", "MoonICAP/0.1.5"),
          ]),
        ),
      )
    }
    "chunks" if args.length() == 3 => emit(@icap.encode_chunks(unbase(args[2])))
    "request" | "preview" | "transaction" if (
        args[1] == "request" && args.length() == 5
      ) ||
      (args[1] == "preview" && args.length() == 6) ||
      (args[1] == "transaction" && args.length() == 7) => {
      let verb = match args[2] {
        "REQMOD" => @icap.Reqmod
        "RESPMOD" => @icap.Respmod
        _ => {
          println("method must be REQMOD or RESPMOD")
          @env.exit(2)
          @icap.Reqmod
        }
      }
      let service = checked(@icap.parse_uri(args[3]))
      let payload = unbase(args[4])
      let http = @icap.prepare_http(
        if verb == Reqmod {
          "POST /upload HTTP/1.1"
        } else {
          "HTTP/1.1 200 OK"
        },
        [
          ("Host", "origin.example"),
          ("Content-Type", "application/octet-stream"),
          ("Content-Length", payload.length().to_string()),
        ],
      ).unwrap()
      let request = @icap.message(
        Request(verb, args[3]),
        headers=[("Host", service.authority)],
        body_kind=if verb == Reqmod { RequestBody } else { ResponseBody },
        body=payload,
        request_headers=if verb == Reqmod { Some(http.http) } else { None },
        response_headers=if verb == Respmod { Some(http.http) } else { None },
      )
      let preview = if args[1] == "preview" ||
        (args[1] == "transaction" && args[5] != "-") {
        if args[5].is_empty() {
          println("invalid preview")
          @env.exit(2)
        }
        let mut n = 0
        for c in args[5].to_array() {
          if c < '0' || c > '9' || n > 1000000 {
            println("invalid preview")
            @env.exit(2)
          }
          n = n * 10 + c.to_int() - 48
        }
        Some(n)
      } else {
        None
      }
      let session = checked(
        @icap.new_session(request, preview~, allow_204=false),
      )
      let first = checked(session.start())
      if args[1] == "transaction" {
        println("initial=" + @base64.encode(first[:]))
        if !args[6].is_empty() {
          for action in checked(session.receive(unbase(args[6]))) {
            match action {
              Send(bytes) => println("send=" + @base64.encode(bytes[:]))
              NeedInput => ()
              Unchanged => println("result=unchanged")
              Adapted(value) => {
                println("result=adapted")
                println("body=" + @base64.encode(value.body[:]))
              }
              Rejected(code, _) => {
                println("result=rejected")
                println("status=" + code.to_string())
              }
            }
          }
        }
        if session.phase() == Done {
          ignore(checked(session.finish()))
        }
      } else {
        println(@base64.encode(first[:]))
      }
    }
    "decode" | "decode-required" if args.length() == 3 =>
      match
        (if args[1] == "decode-required" {
          @icap.decode_required_headers(unbase(args[2]))
        } else {
          @icap.decode(unbase(args[2]))
        }) {
        Err(e) => fail(e)
        Ok(result) => {
          match result.message.start {
            Request(verb, _) => println("method=" + @icap.method_name(verb))
            Response(status, _) => println("status=" + status.to_string())
          }
          println("body=" + @base64.encode(result.message.body[:]))
          println("consumed=" + result.consumed.to_string())
          if result.message.start is Response(200, _) &&
            @icap.header(result.message.headers, "Methods") is Some(_) {
            match @icap.capabilities(result.message) {
              Ok(caps) =>
                println(
                  "capability=" +
                  caps.methods.map(m => @icap.method_name(m)).join(","),
                )
              Err(e) => fail(e)
            }
          }
        }
      }
    _ => {
      println("invalid command or arguments")
      @env.exit(2)
    }
  }
}
