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

    // 216..247 (32): cri-dockerd k8s_* naming roundtrip & validation
    for c_ok in 2 {
        for p_ok in 2 {
            for att_ok in 2 {
                for pref_ok in 2 {
                    for extra_u in 2 {
                        let cname = if c_ok == 1 { "coredns" } else { "bad_c" };
                        let pod = if p_ok == 1 { "coredns-1" } else { "" };
                        let att = if att_ok == 1 { 3 } else { -1 };
                        var formatted = str("keep");
                        let fok = container_config::cridocker_name_format(cname, pod, "kube-system", "u1", att, formatted);
                        let raw: u8[>..] = if fok {
                            if pref_ok == 0 { str("bad_", formatted[4..]) }
                            else if extra_u == 1 { str(formatted[..], "_extra") }
                            else { str(formatted[..]) }
                        } else { str("k8s_bad") };
                        var p = container_config::CriDockerName { attempt: 99, .. };
                        let pok = fok && container_config::cridocker_name_parse(raw[..], p);
                        let want = c_ok == 1 && p_ok == 1 && att_ok == 1 && pref_ok == 1 && extra_u == 0;
                        let post = if pok { p.cname[..] == "coredns" && p.attempt == 3 } else { p.attempt == 99 };
                        law(n, want, pok, post); n += 1;
                    }
                }
            }
        }
    }

    // 248..279 (32): docker_container_create_json validation
    for img_ok in 2 {
        for env_m in 2 {
            for ph_ok in 2 {
                for pc_ok in 2 {
                    for cmd_ok in 2 {
                        var out = str("keep");
                        let ok = container_config::docker_container_create_json(
                            if img_ok == 1 { "nginx:1.25" } else { "" },
                            if cmd_ok == 1 { "/bin/sh" } else { "bad\"cmd" },
                            if env_m == 1 { "A=1" } else { "NOEQ" },
                            if ph_ok == 1 { 8080 } else { 0 },
                            if pc_ok == 1 { 80 } else { 70000 },
                            out,
                        );
                        let want = img_ok == 1 && env_m == 1 && ph_ok == 1 && pc_ok == 1 && cmd_ok == 1;
                        let post = if ok { find(out[..], "\"Image\":\"nginx:1.25\"") >= 0 } else { out[..] == "keep" };
                        law(n, want, ok, post); n += 1;
                    }
                }
            }
        }
    }
}
