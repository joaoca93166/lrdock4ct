defmodule Lrdock4ctWeb.HomePageHTML do
  use Lrdock4ctWeb, :html

  embed_templates "home_page_html/*"

  @doc """
  Renders a home_page form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def home_page_form(assigns)
end
