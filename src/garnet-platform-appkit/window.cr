{% skip_file unless flag?(:darwin) %}

require "garnet-platform/macos_gamepads"

module Garnet::Platform
  # Native macOS `Window` backed directly by `AppKit::MetalWindow` (`appkit.cr`)
  # with zero external C windowing libraries.
  class AppKitWindow < Window
    getter metal_window : AppKit::MetalWindow
    @unified_titlebar : Bool
    @titlebar_height : Int32

    def initialize(@metal_window : AppKit::MetalWindow, options : WindowOptions)
      @unified_titlebar = options.unified_titlebar
      @titlebar_height = options.titlebar_height
      @metal_window.min_size = options.min_size if options.min_size
      @metal_window.vsync = options.vsync
      if @unified_titlebar
        @metal_window.configure_unified_titlebar(@titlebar_height.to_f64)
      end
      if !(dark = options.dark_appearance).nil?
        @metal_window.dark_appearance = dark
      end
      @metal_window.visible = true if options.visible
    end

    def host_kind : HostKind
      HostKind::AppKit
    end

    def text_input_rect=(rect : Tuple(Int32, Int32, Int32, Int32)?) : Nil
      @metal_window.text_input_rect = rect unless closed?
    end

    def poll_events(& : WindowEvent ->) : Bool
      return false if @metal_window.closed?
      open = @metal_window.poll_events
      @metal_window.each_event do |raw|
        translate_event(raw) { |event| yield event }
      end
      @metal_window.each_drop do |paths, x, y|
        yield WindowEvent.drop_files(paths, x.to_f32, y.to_f32)
      end
      yield WindowEvent.close_requested unless open
      open && !@metal_window.closed?
    end

    def wait_events(timeout : Time::Span) : Nil
      @metal_window.wait_events(timeout) unless @metal_window.closed?
    end

    def wake_events : Nil
      AppKit::MetalWindow.post_empty_event
    end

    def framebuffer_size : Tuple(Int32, Int32)
      return {0, 0} if @metal_window.closed?
      @metal_window.framebuffer_size
    end

    def logical_size : Tuple(Int32, Int32)
      return {0, 0} if @metal_window.closed?
      lw, lh = @metal_window.logical_size
      {lw.round.to_i, lh.round.to_i}
    end

    def content_scale : Tuple(Float32, Float32)
      return {1_f32, 1_f32} if @metal_window.closed?
      s = @metal_window.scale.to_f32
      s > 0_f32 ? {s, s} : {1_f32, 1_f32}
    end

    def poll_gamepads(gamepads : Garnet::Input::Gamepads) : Nil
      return if closed?
      gamepads.poll(MacGamepads.samples, focused: focused? && !iconified?)
    end

    def focused? : Bool
      !@metal_window.closed? && @metal_window.focused?
    end

    def iconified? : Bool
      !@metal_window.closed? && @metal_window.iconified?
    end

    def close_requested? : Bool
      @metal_window.close_requested?
    end

    def close_requested=(close_requested : Bool)
      @metal_window.close_requested = close_requested unless @metal_window.closed?
    end

    def closed? : Bool
      @metal_window.closed? || @metal_window.close_requested?
    end

    def close : Nil
      @metal_window.close unless @metal_window.closed?
    end

    def title=(title : String)
      @metal_window.title = title unless @metal_window.closed?
    end

    def visible=(visible : Bool)
      @metal_window.visible = visible unless @metal_window.closed?
    end

    def cursor=(cursor : Garnet::Input::Cursor)
      return if @metal_window.closed?
      @metal_window.cursor_shape = map_cursor(cursor)
    end

    def clipboard : String?
      AppKit.clipboard
    end

    def clipboard=(clipboard : String)
      AppKit.clipboard = clipboard
    end

    def query_modifiers : Garnet::Input::Modifiers
      return Garnet::Input::Modifiers::None if @metal_window.closed?
      AppKitKeyMap.modifiers_from_bits(@metal_window.current_modifiers.value)
    end

    def mode=(mode : WindowMode) : WindowMode
      unless @metal_window.closed?
        @metal_window.mode = case mode
                             in .windowed?   then AppKit::MetalWindow::Mode::Windowed
                             in .fullscreen? then AppKit::MetalWindow::Mode::Fullscreen
                             in .borderless? then AppKit::MetalWindow::Mode::Borderless
                             end
      end
      mode
    end

    def vsync=(enabled : Bool) : Bool
      @metal_window.vsync = enabled unless @metal_window.closed?
      enabled
    end

    def pointer_lock=(locked : Bool) : Bool
      @metal_window.pointer_lock = locked unless @metal_window.closed?
      locked
    end

    def titlebar_insets : Tuple(Int32, Int32)
      return {0, 0} unless @unified_titlebar
      @titlebar_height >= 48 ? {98, 0} : {84, 0}
    end

    def dark_appearance=(dark : Bool) : Bool
      @metal_window.dark_appearance = dark unless @metal_window.closed?
      dark
    end

    def toggle_maximize : Nil
      @metal_window.zoom unless @metal_window.closed?
    end

    def minimize : Nil
      @metal_window.minimize unless @metal_window.closed?
    end

    def begin_drag : Nil
      @metal_window.begin_drag unless @metal_window.closed?
    end

    def native_handles : NativeHandles
      NativeHandles.new(
        ns_window: @metal_window.ns_window,
        ns_view: @metal_window.ns_view,
        metal_layer: @metal_window.metal_layer,
      )
    end

    def sync_metal_layer(width : Int32, height : Int32, scale : Float64) : Nil
      @metal_window.sync_layer(width, height, scale) unless @metal_window.closed?
    end

    def on_live_resize(&block : -> Nil) : Nil
      @metal_window.on_live_resize(&block) unless @metal_window.closed?
    end

    def clear_live_resize : Nil
      @metal_window.clear_live_resize unless @metal_window.closed?
    end

    private def map_cursor(cursor : Garnet::Input::Cursor) : Int32
      case cursor
      in .arrow?             then 0
      in .hand?              then 1
      in .text?              then 2
      in .crosshair?         then 3
      in .resize_horizontal? then 4
      in .resize_vertical?   then 5
      in .move?              then 6
      in .forbidden?         then 7
      in .hidden?            then 8
      end
    end

    private def translate_event(raw : AppKit::Event, & : WindowEvent ->) : Nil
      mods = AppKitKeyMap.modifiers_from_bits(raw.modifiers.value)
      case raw.kind
      in .key_down?
        yield WindowEvent.key(AppKitKeyMap.key(raw.key_code), Garnet::Input::Transition::Press, mods)
      in .key_up?
        yield WindowEvent.key(AppKitKeyMap.key(raw.key_code), Garnet::Input::Transition::Release, mods)
      in .key_repeat?
        yield WindowEvent.key(AppKitKeyMap.key(raw.key_code), Garnet::Input::Transition::Repeat, mods)
      in .text?
        if preview = raw.preedit
          yield WindowEvent.text_editing(preview)
        elsif ch = raw.character
          yield WindowEvent.text(ch.to_s)
        end
      in .mouse_move?
        yield WindowEvent.mouse_move(raw.x.to_f32, raw.y.to_f32, raw.dx.to_f32, raw.dy.to_f32, translate_pointer(raw))
      in .mouse_down?, .mouse_up?
        if button = AppKitKeyMap.mouse_button(raw.button)
          yield WindowEvent.mouse_button(button, raw.kind.mouse_down?, raw.x.to_f32, raw.y.to_f32, mods, translate_pointer(raw))
        end
      in .scroll?
        yield WindowEvent.mouse_scroll(raw.x.to_f32, raw.y.to_f32, raw.dx.to_f32, raw.dy.to_f32)
      in .focus_in?   then yield WindowEvent.focus(true)
      in .focus_out?  then yield WindowEvent.focus(false)
      in .mouse_exit? then yield WindowEvent.cursor_enter(false)
      end
    end

    private def translate_pointer(raw : AppKit::Event) : Garnet::Input::PointerInfo
      case raw.pointer_type
      in .pen?, .eraser?
        Garnet::Input::PointerInfo.pen(raw.pressure, raw.tilt_x, raw.tilt_y,
          eraser: raw.pointer_type.eraser?, in_range: raw.in_range)
      in .touch? then Garnet::Input::PointerInfo::TOUCH
      in .mouse? then Garnet::Input::PointerInfo::MOUSE
      end
    end
  end

  # Scoped `WindowHost` opening a native macOS `AppKitWindow`.
  class AppKitHost
    include WindowHost

    def self.open(options : WindowOptions, & : AppKitWindow ->)
      AppKit::MetalWindow.open(options.width, options.height, options.title,
        visible: false, resizable: options.resizable) do |metal_window|
        yield AppKitWindow.new(metal_window, options)
      end
    end

    def open(options : WindowOptions, & : Window ->)
      AppKitHost.open(options) { |window| yield window }
    end
  end
end

{% if flag?(:darwin) && flag?(:execution_context) && compare_versions(Crystal::VERSION, "1.23.0") < 0 %}
  # Workaround for crystal-lang/crystal#17633 (Crystal < 1.23.0):
  # SYSMON's `transfer_schedulers_blocked_on_syscall` can migrate the process
  # main thread's scheduler onto a ThreadPool worker pthread during blocking
  # file I/O, violating macOS AppKit's main-thread requirement (`pthread_main_np`).
  class Fiber::ExecutionContext::Monitor
    private def transfer_schedulers_blocked_on_syscall : Nil
      main_thread = ExecutionContext.thread_pool.@main_thread
      ExecutionContext.each do |execution_context|
        execution_context.each_scheduler do |scheduler|
          next if execution_context == ExecutionContext.default &&
                  scheduler.responds_to?(:thread?) &&
                  scheduler.thread?.same?(main_thread)
          next unless scheduler.detach_syscall?

          Crystal.trace :sched, "reassociate",
            scheduler: scheduler,
            syscall: scheduler.thread.current_fiber

          pool = ExecutionContext.thread_pool
          pool.detach(scheduler.thread)
          pool.checkout(scheduler)
        end
      end
    end
  end
{% end %}
