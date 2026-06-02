defmodule Lrdock4ctWeb.HomePageController do
  use Lrdock4ctWeb, :controller

  alias Lrdock4ct.Web
  alias Lrdock4ct.Web.HomePage

  def index(conn, _params) do
    homepage = Web.list_homepage()
    render(conn, :index, homepage: homepage)
  end

  def search(conn, %{"query" => query}) do
    redirect(conn, to: ~p"/resources?search=#{query}")
  end

  def new(conn, _params) do
    changeset = Web.change_home_page(%HomePage{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"home_page" => home_page_params}) do
    case Web.create_home_page(home_page_params) do
      {:ok, home_page} ->
        conn
        |> put_flash(:info, "Home page created successfully.")
        |> redirect(to: ~p"/homepage/#{home_page}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    home_page = Web.get_home_page!(id)
    render(conn, :show, home_page: home_page)
  end

  def edit(conn, %{"id" => id}) do
    home_page = Web.get_home_page!(id)
    changeset = Web.change_home_page(home_page)
    render(conn, :edit, home_page: home_page, changeset: changeset)
  end

  def update(conn, %{"id" => id, "home_page" => home_page_params}) do
    home_page = Web.get_home_page!(id)

    case Web.update_home_page(home_page, home_page_params) do
      {:ok, home_page} ->
        conn
        |> put_flash(:info, "Home page updated successfully.")
        |> redirect(to: ~p"/homepage/#{home_page}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, home_page: home_page, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    home_page = Web.get_home_page!(id)
    {:ok, _home_page} = Web.delete_home_page(home_page)

    conn
    |> put_flash(:info, "Home page deleted successfully.")
    |> redirect(to: ~p"/homepage")
  end
end
