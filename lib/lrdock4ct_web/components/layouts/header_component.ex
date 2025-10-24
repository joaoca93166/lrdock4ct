defmodule Lrdock4ctWeb.HeaderComponent do
  use Lrdock4ctWeb, :component
  import Phoenix.Component

  def mount(_params, _session, socket) do
    current_user = socket.assigns[:current_user]
    {:ok, assign(socket, current_user: current_user)}
  end

end
