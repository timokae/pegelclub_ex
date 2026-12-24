defmodule PegelclubExWeb.PlayerController do
  use PegelclubExWeb, :controller

  alias PegelclubEx.Game
  alias PegelclubEx.Game.Player

  plug :put_view, html: PegelclubExWeb.PlayerHTML

  def index(conn, _params) do
    render(conn, :index, players: Game.list_players())
  end

  def new(conn, %{"redirect" => redirect_url}) do
    changeset = Game.change_player(%Player{}, %{})
    render(conn, :new, changeset: changeset, redirect_url: redirect_url)
  end

  def new(conn, _params) do
    redirect_url = ~p"/players"
    changeset = Game.change_player(%Player{}, %{})
    render(conn, :new, changeset: changeset, redirect_url: redirect_url)
  end

  def create(conn, %{"player" => player_params} = params) do
    redirect_to =
      if params["redirect"] do
        URI.decode_www_form(params["redirect"])
      else
        ~p"/players"
      end

    case Game.create_player(player_params) do
      {:ok, _player} ->
        conn
        |> put_flash(:info, "Player created successfully.")
        |> redirect(to: redirect_to)

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new,
          changeset: changeset,
          redirect_url: URI.encode_www_form(redirect_to)
        )
    end
  end

  def edit(conn, %{"id" => id}) do
    changeset =
      Game.get_player!(id)
      |> Game.change_player(%{})

    render(conn, :edit, changeset: changeset)
  end

  def update(conn, %{"id" => id, "player" => player_params}) do
    player = Game.get_player!(id)

    case Game.update_player(player, player_params) do
      {:ok, _player} ->
        conn
        |> put_flash(:info, "Spieler erfolgreich geupdated")
        |> redirect(to: ~p"/players")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, changeset: changeset)
    end
  end
end
