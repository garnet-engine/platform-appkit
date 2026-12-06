require "garnet-platform"
require "./garnet-platform-appkit/keymap"
{% if flag?(:darwin) %}
  require "appkit"
  require "./garnet-platform-appkit/window"
{% end %}
