import std;
import container_config from "..";
fn main() {
    let image = """
    {"config":{"Entrypoint":["/bin/app"],"Cmd":["serve"],"Env":["A=1","B=2"],"WorkingDir":"/srv"}}
    """;
    let options = """
    {"command":["/bin/job"],"args":["$HOME","a\"b"],"env":["B=two","C=","B=3=4"],"workingDir":"/work"}
    """;
    let expected = """
    {"args":["/bin/job","$HOME","a\"b"],"env":["A=1","B=3=4","C="],"cwd":"/work"}
    """;
    var out = str(""); assert(container_config::build_config(image, options, 1024, out) == 0);
    assert(out[..] == trim(expected));
    var other = str(""); assert(container_config::build_config(image, "{}", 1024, other) == 0);
    assert(other[..] == "{\"args\":[\"/bin/app\",\"serve\"],\"env\":[\"A=1\",\"B=2\"],\"cwd\":\"/srv\"}");
    assert(container_config::build_config(image, "{\"env\":[\"x\"]}", 1024, out) == 3);
    assert(container_config::build_config(image, "{\"args\":[1]}", 1024, out) == 2 && out[..] == trim(expected));
    assert(container_config::build_config(image, "{\"workingDir\":\"/../x\"}", 1024, out) == 4);
    assert(container_config::build_config(image, "{\"args\":[\"\\u0000\"]}", 1024, out) == 2);
    print("E2E OK");
}
