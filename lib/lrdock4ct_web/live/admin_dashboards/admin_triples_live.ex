defmodule Lrdock4ctWeb.AdminDashboards.AdminTriplesLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, _session, socket) do
    triplos = Ontology.list_triples()
    {:ok, assign(socket, triplos: triplos, username: "Admin")}
  end



  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
      <aside class="bg-[#14264B] text-white w-64 flex flex-col items-start px-4 py-6">
        <div class="text-2xl font-bold mb-6">Logo</div>
        <nav class="space-y-4">
          <.link navigate={~p"/admin/dashboard"} class="flex items-center space-x-2 hover:underline"><Heroicons.pencil class="w-5 y-5"/><span>Resources</span></.link>
          <.link navigate={~p"/admin/dashboard/categories"} class="flex items-center space-x-2 hover:underline"><Heroicons.star class="w-5 y-5"/><span>Categories</span></.link>
          <.link navigate={~p"/admin/dashboard/courses"} class="flex items-center space-x-2 hover:underline"><Heroicons.book_open class="w-5 y-5"/><span>Courses</span></.link>
          <.link navigate={~p"/admin/dashboard/scholaryears"} class="flex items-center space-x-2 hover:underline"><Heroicons.calendar class="w-5 y-5"/><span>Scholar Years</span></.link>
          <.link navigate={~p"/admin/dashboard/languages"} class="flex items-center space-x-2 hover:underline"><Heroicons.microphone class="w-5 y-5"/><span>Languages</span></.link>
          <.link navigate={~p"/admin/dashboard/concepts"} class="flex items-center space-x-2 hover:underline"><Heroicons.light_bulb class="w-5 y-5"/><span>Concepts</span></.link>
          <.link navigate={~p"/admin/dashboard/relations"} class="flex items-center space-x-2 hover:underline"><Heroicons.link class="w-5 y-5"/><span>Relations</span></.link>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.academic_cap class="w-5 y-5"/><span>Curriculum</span></a>
          <.link navigate={~p"/admin/dashboard/triples"} class="flex items-center space-x-2 hover:underline"><Heroicons.cube class="w-5 y-5"/><span>Triples</span></.link>
        </nav>
      </aside>

      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
        <div class="overflow-x-auto shadow rounded-b">
          <div style="background-color: #657094;" class="text-white px-6 py-4 flex justify-between items-center rounded-t-md shadow">
            <!-- Título -->
            <h2 class="text-lg font-semibold">Triples</h2>
            <div class="flex items-center space-x-6">
              <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
                <Heroicons.bars_3 mini class="w-5 h-5" />
                <span>Filter</span>
              </button>
              <.link navigate={~p"/resources"} class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">
                <Heroicons.plus_circle mini class="w-5 h-5" />
                <span>Add Triple</span>
              </.link>
            </div>
          </div>
          <table class="w-full  bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr>
                <th class="p-3">Subject</th>
                <th class="p-3">Relation</th>
                <th class="p-3">Object</th>
                <th class="p-3">Actions</th>
              </tr>
            </thead>
            <tbody>
              <%= for triplo <- @triplos do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= triplo.subject %></td>
                  <td class="p-3 font-medium"><%= triplo.relation %></td>
                  <td class="p-3 font-medium"><%= triplo.object %></td>
                  <td class="p-3 flex justify-center gap-3">
                    <!-- Botão Edit (usar link de navegação ou button + phx-click) -->
                    <.link
                      navigate={"#"}
                      class="inline-flex items-center hover:bg-[rgb(24,121,59)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(31,145,73)]"
                      style="background-color: #1F9149;"
                    >
                      <!-- Assegura que o SVG usa a cor de texto -->
                      <Heroicons.pencil_square mini class="w-4 h-4 mr-1 text-white" />
                      <span>Edit</span>
                    </.link>

                    <!-- Botão Remove -->
                    <button
                      phx-click="delete"
                      phx-value-id={triplo.id}
                      data-confirm="Are you sure?"
                      class="inline-flex items-center hover:bg-[rgb(183,28,28)] text-white px-3 py-1 rounded shadow-sm transition-opacity duration-150 focus:outline-none focus:ring-2 focus:ring-offset-1 focus:ring-[rgb(217,45,32)]"
                      style="background-color: rgb(217,45,32)"
                    >
                      <Heroicons.trash mini class="w-4 h-4 mr-1 text-white" />
                      <span>Remove</span>
                    </button>
                  </td>
                </tr>
              <% end %>
            </tbody>
          </table>
        </div>
      </main>
    </div>
    """
  end
end
