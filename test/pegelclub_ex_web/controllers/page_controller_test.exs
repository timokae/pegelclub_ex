defmodule PegelclubExWeb.PageControllerTest do
  use PegelclubExWeb.ConnCase

  test "GET / redirects to log in when not logged in", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert redirected_to(conn) == ~p"/users/log_in"
  end

  describe "when logged in" do
    setup :register_and_log_in_user

    test "GET / shows the rules", %{conn: conn} do
      conn = get(conn, ~p"/")
      assert html_response(conn, 200) =~ "Regeln"
    end
  end
end
