defmodule PegelclubExWeb.PlayerHTML do
  use PegelclubExWeb, :html

  alias PegelclubEx.Game.Player

  embed_templates "player_html/*"

  # Declares the attributes of player_form.html.heex
  attr :form, Phoenix.HTML.Form, required: true
  attr :action, :string, required: true
  attr :cancel_link, :string, required: true

  def player_form(assigns)

  def player_type(%Player{guest: true}), do: "Gast"
  def player_type(%Player{}), do: "Stammspieler"
end
