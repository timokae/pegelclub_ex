defmodule PegelclubExWeb.ScoreHTML do
  use PegelclubExWeb, :html

  embed_templates "score_html/*"

  attr :form, Phoenix.HTML.Form, required: true
  attr :action, :string, required: true
  attr :cancel_link, :string, required: true
  def penalty_form(assigns)

  def guest_select_options(players) do
    players
    |> Enum.map(fn p -> [key: p.name, value: p.id] end)
  end

  attr :field, Phoenix.HTML.FormField, required: true
  attr :class, :string, default: nil
  attr :label, :string, default: nil
  attr :type, :string, default: "text"
  attr :rest, :global, include: ~w(min max step required)

  def penalty_input(assigns) do
    ~H"""
    <div class={["field", @class]}>
      <label :if={@label} class="label" for={@field.id}>{@label}</label>

      <div class="control is-flex">
        <input
          type={@type}
          id={@field.id}
          name={@field.name}
          value={Phoenix.HTML.Form.normalize_value(@type, @field.value)}
          class="input mr-5"
          {@rest}
        />

        <div class="is-flex has-gap-5">
          <.penalty_button field={@field} direction={-1} icon="ri-subtract-line" />
          <.penalty_button field={@field} direction={1} icon="ri-add-line" />
        </div>
      </div>
      <.error :for={msg <- @field.errors}>{translate_error(msg)}</.error>
    </div>
    """
  end

  attr :field, Phoenix.HTML.FormField, required: true
  attr :direction, :integer, required: true
  attr :icon, :string, required: true

  def penalty_button(assigns) do
    ~H"""
      <button
        type="button"
        class="button has-no-min-width"
        data-penalty-target={@field.id}
        data-penalty-direction-value={@direction}
      >
        <span class="icon">
          <i class={[@icon, "ri-xl"]}></i>
        </span>
      </button>
    """
  end

  def title(name) do
    if String.ends_with?(name, "s") do
      name
    else
      name <> "s"
    end
  end
end
