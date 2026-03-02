defmodule Lrdock4ctWeb.PublicResourcesLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, session, socket) do
    admin_name = Map.get(session, "admin_username")
    recursos = Ontology.list_recurso()

    {:ok,
     socket
     |> assign(:admin_name, admin_name)
     |> assign(:recursos, recursos)
     |> assign(:page_title, "Learning Resources")}
  end

  def handle_event("validate", _params, socket) do
    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <style>
      table, th, td {
        border: 1px solid #d1d5db; /* gray-300 */
        border-collapse: collapse;
      }
    </style>

    <div class="bg-[#dde1f1] min-h-screen p-10">
      <h1 class="text-3xl text-center font-bold mb-8">LRDock4CT</h1>

      <div class="max-w-xl mx-auto mb-6">
        <input
          type="text"
          placeholder="Search Learning Resource"
          class="w-full px-5 py-3 rounded-full shadow focus:outline-none"
        />
      </div>

      <div class="overflow-x-auto shadow rounded-b">
        <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
          <!-- Título -->
          <h2 class="text-lg font-semibold">Learning Resources</h2>
          <div class="flex items-center space-x-6">
            <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
              <Heroicons.bars_3 mini class="w-5 h-5" />
              <span>Filter</span>
            </button>
            <.link navigate={~p"/resources/new"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
              <Heroicons.plus_circle mini class="w-5 h-5" />
              <span>Add Resource</span>
            </.link>
          </div>
        </div>
        <table class="w-full  table-auto text-left">
          <thead>
            <tr>
              <th class="p-3">Title</th>
              <th class="p-3">Category</th>
              <th class="p-3">Subjects</th>
              <th class="p-3">Scholar Years</th>
              <th class="p-3">View Details</th>
            </tr>
          </thead>
          <tbody>
              <%= for recurso <- @recursos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= recurso.title %></td>
                  <td class="p-3 font-medium"><%= recurso.category.nome %></td>
                  <td class="p-3 font-medium">
                    <%= for subject <- recurso.subjects do %>
                      <span><%= subject.nome %></span><%= unless subject == List.last(recurso.subjects), do: ", " %>
                    <% end %>
                  </td>
                  <td class="p-3 font-medium">
                    <%= for year <- recurso.years do %>
                      <span><%= year.nome %></span><%= unless year == List.last(recurso.years), do: ", " %>
                    <% end %>
                  </td>
                  <td class="p-3 flex justify-center gap-3">
                    <!-- Botão Edit (usar link de navegação ou button + phx-click) -->
                    <.link
                      navigate={~p"/resources/#{recurso.id}"}
                      class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                      style="background-color: #1F9149;"
                    >
                      <Heroicons.plus_circle mini class="w-4 h-4 mr-1 text-white" />
                      More Info
                    </.link>
                  </td>
                </tr>
              <% end %>
            </tbody>
        </table>
      </div>
    </div>
    """
  end
end
