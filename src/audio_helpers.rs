//! Installs the bundled audio helper scripts into Notchix's per-user data folder.
//! The selected device names live in `audio-outputs.txt` and are never replaced here.

use std::fs;
use std::io;
use std::path::Path;

const HELPERS: [(&str, &str); 2] = [
    (
        "Choose-Audio.ps1",
        include_str!("../addons/Choose-Audio.ps1"),
    ),
    (
        "Toggle-Audio.ps1",
        include_str!("../addons/Toggle-Audio.ps1"),
    ),
];

pub fn sync() -> io::Result<()> {
    let dir = crate::store::data_dir();
    fs::create_dir_all(&dir)?;
    for (name, contents) in HELPERS {
        let target = dir.join(name);
        if fs::read_to_string(&target).ok().as_deref() == Some(contents) {
            continue;
        }
        if target.exists() {
            let backup = dir.join(format!("{name}.previous"));
            if !backup.exists() {
                fs::copy(&target, backup)?;
            }
        }
        write_atomically(&target, contents)?;
    }
    Ok(())
}

fn write_atomically(target: &Path, contents: &str) -> io::Result<()> {
    let temp = target.with_extension("ps1.notchix-tmp");
    fs::write(&temp, contents)?;
    match fs::rename(&temp, target) {
        Ok(()) => Ok(()),
        Err(error) => {
            let _ = fs::remove_file(&temp);
            Err(error)
        }
    }
}
