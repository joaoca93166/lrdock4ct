defmodule Lrdock4ct.WebTest do
  use Lrdock4ct.DataCase

  alias Lrdock4ct.Web

  describe "homepage" do
    alias Lrdock4ct.Web.HomePage

    import Lrdock4ct.WebFixtures

    @invalid_attrs %{}

    test "list_homepage/0 returns all homepage" do
      home_page = home_page_fixture()
      assert Web.list_homepage() == [home_page]
    end

    test "get_home_page!/1 returns the home_page with given id" do
      home_page = home_page_fixture()
      assert Web.get_home_page!(home_page.id) == home_page
    end

    test "create_home_page/1 with valid data creates a home_page" do
      valid_attrs = %{}

      assert {:ok, %HomePage{} = home_page} = Web.create_home_page(valid_attrs)
    end

    test "create_home_page/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Web.create_home_page(@invalid_attrs)
    end

    test "update_home_page/2 with valid data updates the home_page" do
      home_page = home_page_fixture()
      update_attrs = %{}

      assert {:ok, %HomePage{} = home_page} = Web.update_home_page(home_page, update_attrs)
    end

    test "update_home_page/2 with invalid data returns error changeset" do
      home_page = home_page_fixture()
      assert {:error, %Ecto.Changeset{}} = Web.update_home_page(home_page, @invalid_attrs)
      assert home_page == Web.get_home_page!(home_page.id)
    end

    test "delete_home_page/1 deletes the home_page" do
      home_page = home_page_fixture()
      assert {:ok, %HomePage{}} = Web.delete_home_page(home_page)
      assert_raise Ecto.NoResultsError, fn -> Web.get_home_page!(home_page.id) end
    end

    test "change_home_page/1 returns a home_page changeset" do
      home_page = home_page_fixture()
      assert %Ecto.Changeset{} = Web.change_home_page(home_page)
    end
  end
end
