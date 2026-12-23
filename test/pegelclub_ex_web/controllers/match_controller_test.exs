defmodule PegelclubExWeb.MatchControllerTest do
  use PegelclubExWeb.ConnCase

  alias PegelclubEx.Game

  setup :register_and_log_in_user

  describe "when no player is present" do
    setup do
      {:ok, match} = Game.create_match(%{played_at: ~D[2020-10-01]})
      %{match: match}
    end

    test "GET /matches renders the list", %{conn: conn} do
      assert html_response(get(conn, ~p"/matches"), 200) =~ "01.10.2020"
    end

    test "GET /matches/:id renders the match", %{conn: conn, match: match} do
      assert html_response(get(conn, ~p"/matches/#{match.id}"), 200) =~ "Match vom 01.10.2020"
    end
  end
end
