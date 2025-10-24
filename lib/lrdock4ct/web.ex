defmodule Lrdock4ct.Web do
  @moduledoc """
  The Web context.
  """

  import Ecto.Query, warn: false
  alias Lrdock4ct.Repo

  alias Lrdock4ct.Web.HomePage

  @doc """
  Returns the list of homepage.

  ## Examples

      iex> list_homepage()
      [%HomePage{}, ...]

  """
  def list_homepage do
    Repo.all(HomePage)
  end

  @doc """
  Gets a single home_page.

  Raises `Ecto.NoResultsError` if the Home page does not exist.

  ## Examples

      iex> get_home_page!(123)
      %HomePage{}

      iex> get_home_page!(456)
      ** (Ecto.NoResultsError)

  """
  def get_home_page!(id), do: Repo.get!(HomePage, id)

  @doc """
  Creates a home_page.

  ## Examples

      iex> create_home_page(%{field: value})
      {:ok, %HomePage{}}

      iex> create_home_page(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_home_page(attrs \\ %{}) do
    %HomePage{}
    |> HomePage.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a home_page.

  ## Examples

      iex> update_home_page(home_page, %{field: new_value})
      {:ok, %HomePage{}}

      iex> update_home_page(home_page, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_home_page(%HomePage{} = home_page, attrs) do
    home_page
    |> HomePage.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a home_page.

  ## Examples

      iex> delete_home_page(home_page)
      {:ok, %HomePage{}}

      iex> delete_home_page(home_page)
      {:error, %Ecto.Changeset{}}

  """
  def delete_home_page(%HomePage{} = home_page) do
    Repo.delete(home_page)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking home_page changes.

  ## Examples

      iex> change_home_page(home_page)
      %Ecto.Changeset{data: %HomePage{}}

  """
  def change_home_page(%HomePage{} = home_page, attrs \\ %{}) do
    HomePage.changeset(home_page, attrs)
  end
end
