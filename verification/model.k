import std;
import container_config from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let commands = ["", "\"command\":[\"job\"],", "\"command\":[],", "\"command\":[\"\"],"];
    let args = ["", "\"args\":[\"x\"],", "\"args\":[],"]; let expected = ["\"run\",\"a\"", "\"run\",\"x\"", "\"run\"", "\"job\",\"a\"", "\"job\",\"x\"", "\"job\"", "\"a\"", "\"x\"", "", "", "", ""];
    let image = "{\"config\":{\"Entrypoint\":[\"run\"],\"Cmd\":[\"a\"],\"Env\":[\"A=1\"]}}";
    var n = 0;
    for a in 4 { for b in 3 { for e in 3 { for dir in 2 { for budget in 3 {
        let env = if e == 0 { "[]" } else { if e == 1 { "[\"A=2\"]" } else { "[\"=x\"]" } };
        let cwd = if dir == 0 { "/" } else { "relative" };
        let opts = str("{", commands[a], args[b], "\"env\":", env, ",\"workingDir\":\"", cwd, "\"}");
        let gold = str("{\"args\":[", expected[3 * a + b], "],\"env\":[\"A=", e + 1, "\"],\"cwd\":\"/\"}");
        var buf = str("!"); let rc = container_config::build_config(image, opts, gold.len + budget - 1, buf);
        let ok = 3 * a + b < 8 && e != 2 && dir == 0 && budget > 0;
        law(n, ok, rc == 0, if ok { buf[1..] == gold[..] } else { buf[..] == "!" }); n += 1;
    } } } } }
}
