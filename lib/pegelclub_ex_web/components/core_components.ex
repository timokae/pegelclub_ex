defmodule PegelclubExWeb.CoreComponents do
  use Phoenix.Component

  attr :field, Phoenix.HTML.FormField, required: true
  attr :class, :string, default: nil
  attr :label, :string, default: nil
  attr :type, :string, default: "text"
  attr :rest, :global, include: ~w(min max step required)

  def input(%{type: "checkbox"} = assigns) do
    assigns =
      assign(
        assigns,
        :checked,
        Phoenix.HTML.Form.normalize_value("checkbox", assigns.field.value)
      )

    ~H"""
    <div class={["field", @class]}>
      <label class="checkbox">
        <input type="hidden" name={@field.name} value="false" />
        <input type="checkbox" id={@field.id} name={@field.name} value="true" checked={@checked} {@rest} />
        {@label}
      </label>

      <.error :for={msg <- @field.errors}>{translate_error(msg)}</.error>
    </div>
    """
  end

  def input(assigns) do
    ~H"""
    <div class={["field", @class]}>
      <label :if={@label} class="label" for={@field.id}>{@label}</label>
      <div class="control">
        <input type={@type} id={@field.id} name={@field.name}
          value={
            if @type != "password",
              do: Phoenix.HTML.Form.normalize_value(@type, @field.value),
              else: nil
          }
          class="input"
          {@rest}
        />
      </div>
      <.error :for={msg <- @field.errors}>{translate_error(msg)}</.error>
    </div>
    """
  end

  slot :inner_block, required: true

  def error(assigns) do
    ~H"""
    <p class="invalid-feedback">{render_slot(@inner_block)}</p>
    """
  end

  @doc """
  Translates an error message using gettext.
  """
  def translate_error({msg, opts}) do
    # When using gettext, we typically pass the strings we want
    # to translate as a static argument:
    #
    #     # Translate "is invalid" in the "errors" domain
    #     dgettext("errors", "is invalid")
    #
    #     # Translate the number of files with plural rules
    #     dngettext("errors", "1 file", "%{count} files", count)
    #
    # Because the error messages we show in our forms and APIs
    # are defined inside Ecto, we need to translate them dynamically.
    # This requires us to call the Gettext module passing our gettext
    # backend as first argument.
    #
    # Note we use the "errors" domain, which means translations
    # should be written to the errors.po file. The :count option is
    # set by Ecto and indicates we should also apply plural rules.
    if count = opts[:count] do
      Gettext.dngettext(PegelclubExWeb.Gettext, "errors", msg, msg, count, opts)
    else
      Gettext.dgettext(PegelclubExWeb.Gettext, "errors", msg, opts)
    end
  end
end
