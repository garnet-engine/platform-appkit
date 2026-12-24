require "spec"
require "../src/garnet-platform-appkit"

describe Garnet::Platform::AppKitKeyMap do
  it "maps macOS virtual key codes, modifiers, and mouse buttons" do
    Garnet::Platform::AppKitKeyMap.key(0x00).should eq Garnet::Input::Key::A
    Garnet::Platform::AppKitKeyMap.key(0x24).should eq Garnet::Input::Key::Enter
    Garnet::Platform::AppKitKeyMap.key(0x37).should eq Garnet::Input::Key::LeftSuper
    Garnet::Platform::AppKitKeyMap.key(0xFF).should eq Garnet::Input::Key::Unknown

    mods = Garnet::Platform::AppKitKeyMap.modifiers_from_bits(1 | 8 | 16)
    mods.shift?.should be_true
    mods.super?.should be_true
    mods.caps_lock?.should be_true
    mods.alt?.should be_false

    Garnet::Platform::AppKitKeyMap.mouse_button(0).should eq Garnet::Input::MouseButton::Left
    Garnet::Platform::AppKitKeyMap.mouse_button(1).should eq Garnet::Input::MouseButton::Right
    Garnet::Platform::AppKitKeyMap.mouse_button(2).should eq Garnet::Input::MouseButton::Middle
  end
end

{% if flag?(:darwin) %}
  describe Garnet::Platform::AppKitHost do
    it "reserves the native traffic lights and accepts live resize callbacks" do
      options = Garnet::Platform::WindowOptions.new(
        width: 240, height: 160, title: "Chrome", visible: false, unified_titlebar: true,
        titlebar_height: 48, dark_appearance: true, graphics_api: Garnet::Platform::GraphicsAPI::Metal,
      )
      Garnet::Platform::AppKitHost.open(options) do |window|
        left, right = window.titlebar_insets
        left.should be > 0
        right.should eq(0)
        window.dark_appearance = false
        window.on_live_resize { window.framebuffer_size }
        window.clear_live_resize
        window.closed?.should be_false
      end
    end

    it "opens an AppKitWindow implementing Garnet::Platform::Window with Metal layer handles" do
      options = Garnet::Platform::WindowOptions.new(
        width: 220, height: 150, title: "AppKit Host Spec", visible: false,
        graphics_api: Garnet::Platform::GraphicsAPI::Metal,
      )
      Garnet::Platform::AppKitHost.open(options) do |window|
        window.host_kind.should eq Garnet::Platform::HostKind::AppKit
        # A device absent from the current hardware snapshot must lose its seat.
        pads = Garnet::Input::Gamepads(Garnet::Input::Gamepad).new
        pads.sample(-1, Garnet::Input::GamepadSample::NEUTRAL)
        pads.assign(-1, 0).should be_true
        window.poll_gamepads(pads)
        pads.device(0).should be_nil
        window.logical_size.should eq({220, 150})
        handles = window.native_handles
        handles.metal_layer.null?.should be_false
        handles.ns_window.null?.should be_false
        handles.ns_view.null?.should be_false

        window.cursor = Garnet::Input::Cursor::Hand
        window.cursor = Garnet::Input::Cursor::Arrow
        window.wake_events
        window.poll_events.should be_true

        window.close_requested = true
        window.closed?.should be_true
        window.close_requested = false
        window.closed?.should be_false
      end
    end
  end
{% end %}

{% if flag?(:darwin) %}
  @[Link(ldflags: "-fobjc-arc '#{__DIR__}/ime.m'")]
  lib AppKitIME
    fun compose = garnet_test_compose(view : Void*)
  end

  it "translates native previews, cancellation and commit in order only while editing" do
    options = Garnet::Platform::WindowOptions.new(width: 220, height: 150, title: "Input", visible: false,
      graphics_api: Garnet::Platform::GraphicsAPI::Metal)
    Garnet::Platform::AppKitHost.open(options) do |window|
      view = window.native_handles.ns_view
      window.text_input_rect = {10, 10, 1, 18}
      AppKitIME.compose(view)
      window.text_input_rect = nil
      AppKitIME.compose(view)
      texts = [] of Tuple(Bool, String)
      window.poll_events do |event|
        texts << {event.kind.text_editing?, event.text} if event.kind.text? || event.kind.text_editing?
      end
      texts.should eq([{true, "みず"}, {true, ""}, {false, "水"}])
    end
  end
{% end %}
