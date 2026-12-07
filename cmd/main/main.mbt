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
fn main {
  let args = @env.args()
  if args.length() < 2 {
    println(
      "MoonICAP: options URI | request METHOD URI BASE64 | preview METHOD URI BASE64 N | chunks BASE64 | decode BASE64",
    )
    @env.exit(2)
  }
  match args[1] {
    "--version" => println("MoonICAP 0.1.2")
    "options" if args.length() == 3 => {
      let service = @icap.parse_uri(args[2]).unwrap()
      emit(
        @icap.encode(
          @icap.message(Request(Options, args[2]), headers=[
            ("Host", service.authority),
            ("User-Agent", "MoonICAP/0.1.2"),
          ]),
        ),
      )
    }
    "chunks" if args.length() == 3 => emit(@icap.encode_chunks(unbase(args[2])))
    "request" | "preview" if args.length() >= 5 => {
      let verb = match args[2] {
        "REQMOD" => @icap.Reqmod
        "RESPMOD" => @icap.Respmod
        _ => {
          println("method must be REQMOD or RESPMOD")
          @env.exit(2)
          @icap.Reqmod
        }
      }
      let service = @icap.parse_uri(args[3]).unwrap()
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
      let preview = if args[1] == "preview" && args.length() == 6 {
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
      let session = @icap.new_session(request, preview~, allow_204=false).unwrap()
      emit(session.start())
    }
    "decode" if args.length() == 3 =>
      match @icap.decode(unbase(args[2])) {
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
