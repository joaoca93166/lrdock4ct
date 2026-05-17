defmodule Lrdock4ctWeb.LiveAuth do
  import Phoenix.LiveView
  import Phoenix.Component

  def on_mount(:require_admin, _params, session, socket) do
    if session["admin_id"] do
      {:cont, assign(socket, :admin_name, session["admin_username"])}
    else
      {:halt, redirect(socket, to: "/admin/login")}
    end
  end

  def on_mount(:require_admin_if_edit, _params, session, socket) do
    case socket.assigns.live_action do
      :edit ->
        if session["admin_id"] do
          {:cont, assign(socket, :admin_name, session["admin_username"])}
        else
          {:halt, redirect(socket, to: "/admin/login")}
        end
      _ ->
        {:cont, socket}
    end
  end
end
