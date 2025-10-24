defmodule Lrdock4ct.Web.HomePage do
  use Ecto.Schema
  import Ecto.Changeset

  schema "homepage" do


    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(home_page, attrs) do
    home_page
    |> cast(attrs, [])
    |> validate_required([])
  end
end
