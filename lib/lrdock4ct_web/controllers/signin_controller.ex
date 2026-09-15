defmodule Lrdock4ctWeb.SigninController do
  use Lrdock4ctWeb, :controller
  alias Lrdock4ct.Accounts

  def new(conn, _params) do
    render(conn, :new)
  end

  def create(conn, %{"username" => username, "email" => email, "password" => password, "confirmpassword" => confirm}) do
    cond do
      password != confirm ->
        conn
        |> put_flash(:error, "Passwords don't match")
        |> redirect(to: ~p"/signin")

      true ->
        case Accounts.create_account(%{
          "username" => username,
          "email" => email,
          "password" => password,
          "role" => "user"
        }) do
          {:ok, _account} ->
            conn
            |> put_flash(:info, "Account created successfully")
            |> redirect(to: ~p"/admin/login")

          {:error, changeset} ->
            errors = Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)
            error_msg = errors |> Map.values() |> List.flatten() |> Enum.join(", ")
            conn
            |> put_flash(:error, "Error creating account: #{error_msg}")
            |> redirect(to: ~p"/signin")
        end
    end
  end
end
