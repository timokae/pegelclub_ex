defmodule PegelclubExWeb.PlayerControllerTest do
  use PegelclubExWeb.ConnCase

  setup :register_and_log_in_user

  @valid_attrs %{name: "Anna", guest: "false", active: "true"}
  @invalid_attrs %{name: ""}

  describe "new" do
    test "cancel link goes to the players list by default", %{conn: conn} do
      html = conn |> get(~p"/players/new") |> html_response(200)

      assert html =~ ~s(href="/players")
      assert html =~ ~s(action="/players?redirect=%2Fplayers")
    end

    test "cancel link and form keep the redirect path", %{conn: conn} do
      html = conn |> get(~p"/players/new?#{[redirect: "/matches/1/scores/new"]}") |> html_response(200)

      assert html =~ ~s(href="/matches/1/scores/new")
      assert html =~ ~s(action="/players?redirect=%2Fmatches%2F1%2Fscores%2Fnew")
    end
  end

  describe "create" do
    test "redirects to the players list by default", %{conn: conn} do
      conn = post(conn, ~p"/players", player: @valid_attrs)

      assert redirected_to(conn) == ~p"/players"
    end

    test "redirects to the redirect path", %{conn: conn} do
      conn = post(conn, ~p"/players?#{[redirect: "/matches/1/scores/new"]}", player: @valid_attrs)

      assert redirected_to(conn) == "/matches/1/scores/new"
    end

    test "renders the form again with errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/players?#{[redirect: "/matches/1/scores/new"]}", player: @invalid_attrs)
      html = html_response(conn, 200)

      assert html =~ "Neuer Spieler"
      assert html =~ ~s(href="/matches/1/scores/new")
    end
  end
end
