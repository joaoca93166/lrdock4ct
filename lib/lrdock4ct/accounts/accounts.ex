defmodule Lrdock4ct.Accounts do
  @moduledoc """
  The Accounts context.
  """

  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo
  alias Lrdock4ct.Accounts.Account

  def create_account(attrs \\ %{}) do
    %Account{}
    |> Account.changeset(attrs)
    |> Repo.insert()
  end

  def create_admin(attrs \\ %{}) do
    attrs |> Map.put("role", "admin") |> create_account()
  end

  def authenticate(username, password) do
    case Repo.get_by(Account, username: username) do
      nil ->
        Pbkdf2.no_user_verify()
        {:error, "Utilizador não encontrado"}
      %Account{} = account ->
        if Pbkdf2.verify_pass(password, account.password_hash) do
          {:ok, account}
        else
          {:error, "Password incorreta"}
        end
    end
  end

  def get_account!(id), do: Repo.get!(Account, id)
  def get_account_by_username(username), do: Repo.get_by(Account, username: username)

  # Mantém compatibilidade com código existente que usa authenticate_admin
  def authenticate_admin(username, password) do
    case authenticate(username, password) do
      {:ok, %Account{role: :admin} = account} -> {:ok, account}
      {:ok, _} -> {:error, "Sem permissões de admin"}
      error -> error
    end
  end

end
