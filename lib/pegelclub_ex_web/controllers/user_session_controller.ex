defmodule PegelclubExWeb.UserSessionController do
  use PegelclubExWeb, :controller

  alias PegelclubEx.Accounts
  alias PegelclubExWeb.UserAuth

  plug :put_view, html: PegelclubExWeb.UserSessionHTML

  def new(conn, _params) do
    form = Phoenix.Component.to_form(%{}, as: :user)
    render(conn, :new, form: form, error_message: nil)
  end

  def create(conn, %{"user" => user_params}) do
    %{"email" => email, "password" => password} = user_params

    if user = Accounts.get_user_by_email_and_password(email, password) do
      UserAuth.log_in_user(conn, user, user_params)
    else
      form = Phoenix.Component.to_form(Map.take(user_params, ["email"]), as: :user)

      # In order to prevent user enumeration attacks, don't disclose whether the email is registered.
      render(conn, :new, form: form, error_message: "Invalid email or password")
    end
  end

  def delete(conn, _params) do
    conn
    |> put_flash(:info, "Logged out successfully.")
    |> UserAuth.log_out_user()
  end
end
