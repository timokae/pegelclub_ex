defmodule PegelclubExWeb.Layouts do
  use PegelclubExWeb, :html

  embed_templates "layouts/*"

  attr :current_user, :any, default: nil
  def user_menu(assigns)
end
