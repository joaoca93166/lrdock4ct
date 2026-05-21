defmodule Lrdock4ctWeb do
  @moduledoc """
  The entrypoint for defining your web interface, such
  as controllers, components, channels, and so on.

  This can be used in your application as:

      use Lrdock4ctWeb, :controller
      use Lrdock4ctWeb, :html

  The definitions below will be executed for every controller,
  component, etc, so keep them short and clean, focused
  on imports, uses and aliases.

  Do NOT define functions inside the quoted expressions
  below. Instead, define additional modules and import
  those modules here.
  """

  def static_paths, do: ~w(assets fonts images uploads favicon.ico robots.txt)

  def router do
    quote do
      use Phoenix.Router, helpers: false

      # Import common connection and controller functions to use in pipelines
      import Plug.Conn
      import Phoenix.Controller
      import Phoenix.LiveView.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  def controller do
    quote do
      use Phoenix.Controller,
        formats: [:html, :json],
        layouts: [html: Lrdock4ctWeb.Layouts]

      use Gettext, backend: Lrdock4ctWeb.Gettext

      import Plug.Conn

      unquote(verified_routes())
    end
  end

  def live_view do
    quote do
      use Phoenix.LiveView,
        layout: {Lrdock4ctWeb.Layouts, :app}

      unquote(html_helpers())
    end
  end

  def live_component do
    quote do
      use Phoenix.LiveComponent

      unquote(html_helpers())
    end
  end

  def component do
    quote do
      use Phoenix.Component

      import Phoenix.Component
      import Phoenix.VerifiedRoutes
      import Lrdock4ctWeb.Gettext
      alias Lrdock4ctWeb.Router.Helpers, as: Routes
      unquote(verified_routes())
    end
  end

  def html do
    quote do
      use Phoenix.Component

      import Phoenix.HTML
      import Phoenix.HTML.Form

      import Phoenix.Controller, only: [get_csrf_token: 0]


      # Importa helpers e componentes personalizados
      import Lrdock4ctWeb.CoreComponents
      import Lrdock4ctWeb.Gettext
      alias Phoenix.LiveView.JS
      alias Phoenix.HTML.Form
      alias Lrdock4ctWeb.Router.Helpers, as: Routes

      unquote(html_helpers())
      unquote(verified_routes())
    end
  end

  defp html_helpers do
    quote do
      # Translation
      use Gettext, backend: Lrdock4ctWeb.Gettext

      # HTML escaping functionality
      import Phoenix.HTML
      import Phoenix.HTML.Form
      # Core UI components
      import Phoenix.Component
      import Lrdock4ctWeb.CoreComponents

      # Shortcut for generating JS commands
      alias Phoenix.LiveView.JS
      alias Phoenix.HTML.Form
      # Routes generation with the ~p sigil
      unquote(verified_routes())
    end
  end

  def verified_routes do
    quote do
      use Phoenix.VerifiedRoutes,
        endpoint: Lrdock4ctWeb.Endpoint,
        router: Lrdock4ctWeb.Router,
        statics: Lrdock4ctWeb.static_paths()
    end
  end

  def view do
    quote do
      use Phoenix.View,
        root: "lib/lrdock4ct_web/templates/resources",
        namespace: Lrdock4ctWeb

      import Phoenix.Controller,
        only: [get_flash: 1, get_flash: 2, view_module: 1, view_template: 1]

      unquote(view_helpers())
    end
  end

  defp view_helpers do
    quote do
      import Phoenix.View
      import Lrdock4ctWeb.ErrorHTML
      alias Lrdock4ctWeb.Router.Helpers, as: Routes
    end
  end


  @doc """
  When used, dispatch to the appropriate controller/live_view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
