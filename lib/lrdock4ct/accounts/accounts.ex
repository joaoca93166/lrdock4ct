defmodule Lrdock4ct.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo
  alias Lrdock4ct.Accounts.Admin
  #alias Argon2

  # Criação de admin com hashing da password
  def create_admin(attrs \\ %{}) do
    %Admin{}
    |> Admin.changeset(attrs)
    |> Repo.insert()
  end

  # Autenticação de um admin
  def authenticate_admin(username, password) do
    case get_admin_by_username(username) do
      nil ->
        {:error, "Utilizador não encontrado"}

      %Admin{} = admin ->
        if admin.password == password do
          {:ok, admin}
        else
          {:error, "Password incorreta"}
        end
    end
  end

  def get_admin!(id), do: Repo.get!(Admin, id)

  def get_admin_by_username(username) do
    Repo.get_by(Admin, username: username)
  end

end
