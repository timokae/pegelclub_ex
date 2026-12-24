defmodule PegelclubExWeb.MatchController do
  use PegelclubExWeb, :controller

  alias PegelclubEx.{Game, Repo}
  alias PegelclubEx.Game.{Match}

  plug :put_view, html: PegelclubExWeb.MatchHTML

  def index(conn, _params) do
    matches = Game.list_matches()
    stats = Game.all_match_stats()

    render(conn, :index, matches: matches, stats: stats)
  end

  def new(conn, _params) do
    changeset = Game.change_match(%Match{}, %{played_at: Date.utc_today()})

    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"match" => match_params}) do
    case Game.create_match_with_scores(match_params) do
      {:ok, match} ->
        conn
        |> put_flash(:info, "Match created successfully.")
        |> redirect(to: ~p"/match_live/#{match.id}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    match =
      id
      |> Game.get_match!()
      |> Repo.preload(scores: :player)

    render(conn, :show,
      match: match,
      scores: Game.match_scores_sorted_by_name(match),
      match_stats: Game.match_stats(match)
    )
  end

  def delete(conn, %{"id" => id}) do
    match = Game.get_match!(id)
    {:ok, _match} = Game.delete_match(match)

    conn
    |> put_flash(:info, "Spielstand erfolgreich gelöscht!")
    |> redirect(to: ~p"/matches")
  end
end
