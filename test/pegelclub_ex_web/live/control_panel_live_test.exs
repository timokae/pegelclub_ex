defmodule PegelclubExWeb.ControlPanelLiveTest do
  use PegelclubExWeb.ConnCase

  import Phoenix.LiveViewTest

  alias PegelclubEx.Game
  alias PegelclubEx.Game.ControlPanelServer

  @penalties [
    :penalty_pudel,
    :penalty_25,
    :penalty_50,
    :penalty_75,
    :penalty_100,
    :penalty_125,
    :penalty_150,
    :penalty_175,
    :penalty_500
  ]

  setup :register_and_log_in_user

  setup %{conn: conn} do
    {:ok, _} = Game.create_player(%{name: "Anna", guest: false})
    {:ok, match} = Game.create_match_with_scores(%{"played_at" => "2020-10-01"})
    [score] = Game.match_scores_sorted_by_name(match)
    {:ok, view, _html} = live(conn, ~p"/control_panel_live/#{match}")

    %{score: score, view: view}
  end

  for penalty <- @penalties do
    test "adds and undoes #{penalty}", %{view: view, score: score} do
      penalty = unquote(penalty)

      select_player(view, score)
      view |> element("##{penalty}") |> render_click()
      sync(view)

      assert Map.get(Game.get_score!(score.id), penalty) == 1
      assert has_element?(view, "#feed li")

      view |> element("#feed li button") |> render_click()
      sync(view)

      assert Map.get(Game.get_score!(score.id), penalty) == 0
      refute has_element?(view, "#feed li")
    end
  end

  describe "a value that is not a penalty" do
    # The matches with the next and previous id must exist.
    # Without the check, the score moves to one of them.
    setup do
      [first, middle, last] = for day <- 2..4, do: create_match(Date.new!(2020, 10, day))
      assert [first.id, last.id] == [middle.id - 1, middle.id + 1]

      [score | _] = Game.match_scores_sorted_by_name(middle)
      %{match: middle, score: score}
    end

    test "is ignored when added", %{conn: conn, match: match, score: score} do
      {:ok, view, _html} = live(conn, ~p"/control_panel_live/#{match}")

      select_player(view, score)
      render_click(view, "select-penalty", %{"value" => "match_id"})
      sync(view)

      assert Game.get_score!(score.id).match_id == match.id
    end

    test "is ignored when undone", %{conn: conn, match: match, score: score} do
      {:ok, view, _html} = live(conn, ~p"/control_panel_live/#{match}")

      render_click(view, "decrement", %{
        "item-id" => "unknown",
        "penalty" => "match_id",
        "score-id" => score.id
      })

      sync(view)

      assert Game.get_score!(score.id).match_id == match.id
    end
  end

  defp create_match(date) do
    {:ok, match} = Game.create_match_with_scores(%{"played_at" => date})
    match
  end

  defp select_player(view, score) do
    view |> element("input[name=name][value='#{score.id}']") |> render_click()
  end

  # The view and the ControlPanelServer send messages to each other.
  # Each call waits until the process has handled its earlier messages.
  defp sync(view) do
    render(view)
    # The server first gets the broadcast and then casts the item to itself.
    :sys.get_state(ControlPanelServer)
    :sys.get_state(ControlPanelServer)
    render(view)
  end
end
