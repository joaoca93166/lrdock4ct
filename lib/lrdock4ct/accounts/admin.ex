defmodule Lrdock4ct.Accounts.Admin do
  use Ecto.Schema
  import Ecto.Changeset
  #alias Argon2


  schema "admins" do
    field :username, :string
    field :email, :string
    field :password, :string

    timestamps()
  end

  @doc false
  def changeset(admin, attrs) do
    admin
    |> cast(attrs, [:username, :email, :password])
    |> validate_required([:username, :email, :password])
    |> unique_constraint(:email)
    |> validate_length(:password, min: 6)
    #|> put_password_hash()
  end


  #defp put_password_hash(%Ecto.Changeset{valid?: true, changes: %{password: password}} = changeset) do
  #  change(changeset, password_hash: Argon2.hash_pwd_salt(password))
  #end

  #defp put_password_hash(changeset), do: changeset


end
