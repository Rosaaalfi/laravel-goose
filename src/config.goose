import os;

fn load_config_text(path: u8[:]) -> u8[], u8[] {
    var text: u8[>..] = [];
    guard read_file(path, text) else {
        return [], str("cannot read config: ", path);
    }
    return text, "";
}
