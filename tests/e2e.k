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

    // cri-dockerd naming & Docker Engine API container create JSON
    var dname = str("");
    assert(container_config::cridocker_name_format("app", "web-0", "default", "uid-1", 2, dname));
    assert(dname[..] == "k8s_app_web-0_default_uid-1_2");
    var parsed = container_config::CriDockerName { .. };
    assert(container_config::cridocker_name_parse(dname[..], parsed) && parsed.cname[..] == "app" && parsed.attempt == 2);
    assert(!container_config::cridocker_name_format("bad_c", "web-0", "default", "uid-1", 0, dname));
    var djson = str("");
    assert(container_config::docker_container_create_json("rancher/mirrored-pause:3.6", "/pause", "K3S=1", 8080, 80, djson));
    assert(find(djson[..], "\"80/tcp\":[{\"HostPort\":\"8080\"}]") >= 0);
    assert(!container_config::docker_container_create_json("rancher/mirrored-pause:3.6", "/pause", "K3S=1", 0, 80, djson));
    print("E2E OK");
}
