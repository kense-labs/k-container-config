namespace container_config;
import std;
import .internal.config_val;
import json;
fn config_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "expected image and override objects"; } if rc == 2 { return "invalid argv"; } if rc == 3 { return "invalid environment"; } if rc == 4 { return "invalid working directory"; } return "process exceeds budget";
}
fn strings(p: const config_val::Pool&, id: i64, items: i64[>..]&) -> bool {
    if id < 0 || p.vals[id].kind == config_val::KIND_NULL { return true; }
    if p.vals[id].kind != config_val::KIND_ARR || config_val::arr_len(p, id) > 256 { return false; }
    for j in config_val::arr_len(p, id) {
        let item = config_val::arr_get(p, id, j);
        if item < 0 || p.vals[item].kind != config_val::KIND_STR || contains(config_val::as_str(p, item), 0) { return false; }
        items.push(item);
    }
    return true;
}
fn write_list(p: const config_val::Pool&, ids: const i64[:], out: u8[>..]&) {
    out.push(91); for j in ids.len { if j > 0 { out.push(44); } json::format_string(out, config_val::as_str(p, ids[j])); } out.push(93);
}
// Produce the args, env and cwd fields of an OCI process. No shell expansion.
fn build_config(image: const u8[:], options: const u8[:], budget: i64, out: u8[>..]&) -> i64 {
    if image.len > 1048576 || options.len > 262144 { return 1; }
    var p = config_val::Pool { .. }; let root, err = config_val::parse_json(p, image); let opts, fault = config_val::parse_json(p, options);
    if root < 0 || opts < 0 || err.len != 0 || fault.len != 0 || p.vals[root].kind != config_val::KIND_OBJ || p.vals[opts].kind != config_val::KIND_OBJ { return 1; }
    let config = config_val::obj_get(p, root, "config");
    if config < 0 || p.vals[config].kind != config_val::KIND_OBJ { return 1; }
    var argv: i64[>..] = [];
    for j in 2 {
        let key = if j == 0 { "command" } else { "args" }; let fallback = if j == 0 { "Entrypoint" } else { "Cmd" };
        let override = config_val::obj_get(p, opts, key);
        let src = if override >= 0 { override } else { config_val::obj_get(p, config, fallback) };
        if !strings(p, src, argv) { return 2; }
    }
    if argv.len == 0 || config_val::as_str(p, argv[0]).len == 0 { return 2; }
    var entries: i64[>..] = []; var env: i64[>..] = [];
    if !strings(p, config_val::obj_get(p, config, "Env"), entries) || !strings(p, config_val::obj_get(p, opts, "env"), entries) { return 3; }
    for entry in entries {
        let text = config_val::as_str(p, entry); let equal = find(text, "=");
        if equal <= 0 { return 3; }
        var pos = env.len;
        for i in env.len { let old = config_val::as_str(p, env[i]); if find(old, "=") == equal && old[0..equal] == text[0..equal] { pos = i; break; } }
        if pos == env.len { env.push(entry); } else { env[pos] = entry; }
    }
    var wd = config_val::obj_get(p, opts, "workingDir"); if wd < 0 { wd = config_val::obj_get(p, config, "WorkingDir"); }
    if wd >= 0 && p.vals[wd].kind != config_val::KIND_STR { return 4; }
    let raw = config_val::as_str(p, wd); let cwd = if raw.len == 0 { "/" } else { raw };
    if cwd[0] != 47 || contains(cwd, 0) { return 4; }
    for part in split(cwd, 47) { if part == ".." { return 4; } }
    var buf = str("{\"args\":"); write_list(p, argv, buf); buf.append(",\"env\":"); write_list(p, env, buf); buf.append(",\"cwd\":"); json::format_string(buf, cwd); buf.push(125);
    if buf.len > budget { return 5; } out.append(buf); return 0;
}
