defmodule PegelclubExWeb.PageController do
  use PegelclubExWeb, :controller

  plug :put_view, html: PegelclubExWeb.PageHTML

  def index(conn, _params) do
    render(conn, :index, players: PegelclubEx.Game.list_regulars())
  end
end
