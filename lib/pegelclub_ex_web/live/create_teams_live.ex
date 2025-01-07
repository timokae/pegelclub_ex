defmodule PegelclubExWeb.CreateTeamsLive do
  use PegelclubExWeb, :live_view

  alias PegelclubEx.Game

  def mount(%{"id" => id}, _session, socket) do
    match = Game.get_match!(id)

    players =
      match
      |> Game.match_scores_sorted_by_name()
      |> Enum.filter(fn score -> score.is_present end)
      |> Map.new(fn score ->
        {score.player.id, %{name: score.player.name, selected: true, id: score.player.id}}
      end)

    socket =
      socket
      |> assign(:match, match)
      |> assign(:players, players)
      |> assign(:generated_teams, [])

    {:ok, socket}
  end

  def handle_event("toggle-player", %{"value" => id}, socket) do
    socket =
      update(socket, :players, fn players ->
        Map.update!(players, String.to_integer(id), fn player ->
          %{player | selected: !player.selected}
        end)
      end)

    {:noreply, socket}
  end

  def handle_event("pairs", _params, socket) do
    teams =
      socket.assigns.players
      |> Map.values()
      |> Enum.filter(fn player -> player.selected end)
      |> Enum.shuffle()
      |> Enum.chunk_every(2)

    socket = assign(socket, :generated_teams, teams)

    {:noreply, socket}
  end

  def handle_event("two-teams", _params, socket) do
    players =
      socket.assigns.players
      |> Map.values()
      |> Enum.filter(fn player -> player.selected end)

    team_size =
      players
      |> length()
      |> Kernel./(2)
      |> round()
      |> max(1)

    teams =
      players
      |> Enum.shuffle()
      |> Enum.chunk_every(team_size)

    socket = assign(socket, :generated_teams, teams)

    {:noreply, socket}
  end
end
