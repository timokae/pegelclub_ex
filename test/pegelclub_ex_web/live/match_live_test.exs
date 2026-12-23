defmodule PegelclubExWeb.MatchLiveTest do
  use PegelclubExWeb.ConnCase

  import Phoenix.LiveViewTest

  alias PegelclubEx.{Game, Repo}

  setup :register_and_log_in_user

  setup do
    {:ok, _} = Game.create_player(%{name: "Anna", guest: false})
    {:ok, match} = Game.create_match_with_scores(%{"played_at" => "2020-10-01"})
    %{match: Repo.preload(match, :scores)}
  end

  test "renders when no player is present", %{conn: conn, match: match} do
    for score <- match.scores, do: {:ok, _} = Game.update_score_penalties(score, %{is_present: false})

    {:ok, _view, html} = live(conn, ~p"/match_live/#{match.id}")

    assert html =~ "Anna"
    # Only the legend shows the icons. Absent players get no king or saver icon.
    assert count(html, "ri-fire-fill") == 1
    assert count(html, "ri-leaf-fill") == 1
  end

  test "marks the present player as penalty king and saver", %{conn: conn, match: match} do
    {:ok, _view, html} = live(conn, ~p"/match_live/#{match.id}")

    assert count(html, "ri-fire-fill") == 2
    assert count(html, "ri-leaf-fill") == 2
  end

  defp count(html, text), do: length(String.split(html, text)) - 1
end
