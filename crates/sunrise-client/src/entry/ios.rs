//! Start the physical-device prototype from resources prepared on another machine.
use std::io;
use std::path::PathBuf;
use std::process::Command;

pub(super) fn configure(command: &mut Command) -> io::Result<()> {
    let sandbox = std::env::var_os("HOME")
        .map(PathBuf::from)
        .filter(|path| path.is_absolute())
        .ok_or_else(|| io::Error::new(io::ErrorKind::NotFound, "iOS app sandbox is unavailable"))?;
    let documents = sandbox.join("Documents");
    let game = documents.join("game");
    let resources = documents.join("resources");
    let home = sandbox.join("Library/Application Support/Starling");
    std::fs::create_dir_all(&game)?;
    std::fs::create_dir_all(&home)?;

    // LaunchArguments snapshots these values; it doesn't spawn this command.
    command.current_dir(&game);
    command.arg("--game-dir").arg(&game);
    command.arg("--resources").arg(&resources);
    command.arg("--home").arg(&home);
    command.args(["--render-distance", "4"]);
    if resources.join(sunrise_core::prepared_profile::MANIFEST).is_file() {
        // Open a test world directly; the prototype does not require mobile menu controls.
        command.args(["--world", "iOS Prototype"]);
    }
    Ok(())
}
