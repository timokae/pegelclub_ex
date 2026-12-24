defmodule PegelclubExWeb.PageHTML do
  use PegelclubExWeb, :html

  embed_templates "page_html/*"

  attr :players, :list, required: true
  def rules(assigns)
end
