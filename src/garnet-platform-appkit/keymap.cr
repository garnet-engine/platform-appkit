module Garnet::Platform
  # Maps macOS virtual key codes (`kVK_*`), AppKit modifier bitmasks, and
  # NSEvent mouse button numbers to neutral `Garnet::Input` values.
  module AppKitKeyMap
    alias K = Garnet::Input::Key

    KEYS = {
      0x00 => K::A, 0x01 => K::S, 0x02 => K::D, 0x03 => K::F,
      0x04 => K::H, 0x05 => K::G, 0x06 => K::Z, 0x07 => K::X,
      0x08 => K::C, 0x09 => K::V, 0x0B => K::B, 0x0C => K::Q,
      0x0D => K::W, 0x0E => K::E, 0x0F => K::R, 0x10 => K::Y,
      0x11 => K::T, 0x12 => K::Num1, 0x13 => K::Num2, 0x14 => K::Num3,
      0x15 => K::Num4, 0x16 => K::Num6, 0x17 => K::Num5, 0x18 => K::Equal,
      0x19 => K::Num9, 0x1A => K::Num7, 0x1B => K::Minus, 0x1C => K::Num8,
      0x1D => K::Num0, 0x1E => K::RightBracket, 0x1F => K::O, 0x20 => K::U,
      0x21 => K::LeftBracket, 0x22 => K::I, 0x23 => K::P, 0x24 => K::Enter,
      0x25 => K::L, 0x26 => K::J, 0x27 => K::Apostrophe, 0x28 => K::K,
      0x29 => K::Semicolon, 0x2A => K::Backslash, 0x2B => K::Comma, 0x2C => K::Slash,
      0x2D => K::N, 0x2E => K::M, 0x2F => K::Period, 0x30 => K::Tab,
      0x31 => K::Space, 0x32 => K::GraveAccent, 0x33 => K::Backspace, 0x35 => K::Escape,
      0x36 => K::RightSuper, 0x37 => K::LeftSuper, 0x38 => K::LeftShift, 0x39 => K::CapsLock,
      0x3A => K::LeftAlt, 0x3B => K::LeftControl, 0x3C => K::RightShift, 0x3D => K::RightAlt,
      0x3E => K::RightControl, 0x41 => K::KpDecimal, 0x43 => K::KpMultiply, 0x45 => K::KpAdd,
      0x47 => K::NumLock, 0x4B => K::KpDivide, 0x4C => K::KpEnter, 0x4E => K::KpSubtract,
      0x51 => K::KpEqual, 0x52 => K::Kp0, 0x53 => K::Kp1, 0x54 => K::Kp2,
      0x55 => K::Kp3, 0x56 => K::Kp4, 0x57 => K::Kp5, 0x58 => K::Kp6,
      0x59 => K::Kp7, 0x5B => K::Kp8, 0x5C => K::Kp9, 0x60 => K::F5,
      0x61 => K::F6, 0x62 => K::F7, 0x63 => K::F3, 0x64 => K::F8,
      0x65 => K::F9, 0x67 => K::F11, 0x6D => K::F10, 0x6F => K::F12,
      0x72 => K::Insert, 0x73 => K::Home, 0x74 => K::PageUp, 0x75 => K::Delete,
      0x76 => K::F4, 0x77 => K::End, 0x78 => K::F2, 0x79 => K::PageDown,
      0x7A => K::F1, 0x7B => K::Left, 0x7C => K::Right, 0x7D => K::Down,
      0x7E => K::Up,
    }

    MOD_BITS = {
      {1, Garnet::Input::Modifiers::Shift},
      {2, Garnet::Input::Modifiers::Control},
      {4, Garnet::Input::Modifiers::Alt},
      {8, Garnet::Input::Modifiers::Super},
      {16, Garnet::Input::Modifiers::CapsLock},
    }

    def self.key(code : Int32) : Garnet::Input::Key
      KEYS[code]? || K::Unknown
    end

    def self.modifiers_from_bits(bits : Int32) : Garnet::Input::Modifiers
      out_mods = Garnet::Input::Modifiers::None
      MOD_BITS.each { |(bit, flag)| out_mods |= flag if (bits & bit) != 0 }
      out_mods
    end

    # NSEvent buttonNumber: 0=Left, 1=Right, 2=Middle, 3+=Extra.
    def self.mouse_button(button : Int32) : Garnet::Input::MouseButton?
      Garnet::Input::MouseButton.from_value?(button)
    end
  end
end
