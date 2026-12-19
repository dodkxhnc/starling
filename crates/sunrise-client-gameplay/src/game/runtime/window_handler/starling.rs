//! Starling's part of window_handler.rs, out of Sunrise's file (tools/starling/move_out.py): what Starling
//! adds there lives here, so a sync with Sunrise meets only the `mod` line.
#![allow(clippy::wildcard_imports)]

#[allow(unused_imports)]
use super::*;

/// `event`'s key without the modifiers held. On Android and iOS, winit does not expose the
/// modifier supplement, so use the logical key. Keep the cfg out of `window_event`, which mods target.
pub(super) fn key_without_modifiers(event: &winit::event::KeyEvent) -> winit::keyboard::Key {
    #[cfg(not(any(target_os = "android", target_os = "ios")))]
    {
        use winit::platform::modifier_supplement::KeyEventExtModifierSupplement;
        event.key_without_modifiers()
    }
    #[cfg(any(target_os = "android", target_os = "ios"))]
    {
        event.logical_key.clone()
    }
}
