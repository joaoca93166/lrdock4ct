defmodule Lrdock4ctWeb.LoginController do
  use Lrdock4ctWeb, :controller

  alias Lrdock4ct.Accounts
  def new(conn, _params) do
    render(conn, :new, error_message: nil)
  end


  def create(conn, %{"admin" => %{"username" => username, "password" => password}}) do
    case Accounts.authenticate_admin(username, password) do
      {:ok, admin} ->
        conn
        |> put_session(:admin_id, admin.id)
        |> put_session(:admin_username, admin.username)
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
