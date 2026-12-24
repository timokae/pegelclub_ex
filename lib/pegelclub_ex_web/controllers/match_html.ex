defmodule PegelclubExWeb.MatchHTML do
  use PegelclubExWeb, :html

  embed_templates "match_html/*"

  attr :form, Phoenix.HTML.Form, required: true
  attr :action, :string, required: true

  def match_form(assigns)

  def player_symbol(score) do
    if score.is_present do
      if score.player.guest do
        "🔹"
      else
        "🟢"
      end
    else
      "🔴"
    end
  end

  def pudel_king_symbol(score, pudel_king_value) do
    if score.penalty_pudel == pudel_king_value do
      "👑"
    else
      ""
    end
  end
end
