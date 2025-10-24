defmodule Lrdock4ct.WebFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `Lrdock4ct.Web` context.
  """

  @doc """
  Generate a home_page.
  """
  def home_page_fixture(attrs \\ %{}) do
    {:ok, home_page} =
      attrs
      |> Enum.into(%{

      })
      |> Lrdock4ct.Web.create_home_page()

    home_page
  end
end
