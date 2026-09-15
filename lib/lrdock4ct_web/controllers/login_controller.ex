defmodule Lrdock4ctWeb.LoginController do
  use Lrdock4ctWeb, :controller

  alias Lrdock4ct.Accounts
  def new(conn, _params) do
    render(conn, :new, error_message: nil)
  end


  def create(conn, %{"username" => username, "password" => password}) do
    case Accounts.authenticate(username, password) do
      {:ok, account} ->
        conn
        |> put_session(:admin_id, account.id)          # mantém para compatibilidade
        |> put_session(:account_id, account.id)
        |> put_session(:admin_username, account.username)
        |> put_session(:role, to_string(account.role))
        |> redirect(to: ~p"/admin/dashboard")

      {:error, reason} ->
        render(conn, :new, error_message: reason)
    end
  end

  def delete(conn, _params) do
    conn
    |> configure_session(drop: true)
    |> redirect(to: ~p"/admin/login")
  end
end
