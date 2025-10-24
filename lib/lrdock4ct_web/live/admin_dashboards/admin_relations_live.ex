defmodule Lrdock4ctWeb.AdminDashboards.AdminRelationsLive do
  use Lrdock4ctWeb, :live_view
  alias Lrdock4ct.Ontology

  def mount(_params, _session, socket) do
    relacoes = Ontology.list_relacao()
    {:ok, assign(socket, relacoes: relacoes, username: "Admin")}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    relacao = Ontology.get_relacao(id)
    {:ok, _} = Ontology.delete_relacao(relacao)
    relacoes = Enum.reject(socket.assigns.relacoes, &(&1.id == relacao.id))
    {:noreply, assign(socket, relacoes: relacoes)}
  end

  def render(assigns) do
    ~H"""
    <div class="flex h-screen">
      <!-- Sidebar -->
      <aside class="bg-[#14264B] text-white w-64 flex flex-col items-start px-4 py-6">
        <div class="text-2xl font-bold mb-6">Logo</div>
        <nav class="space-y-4">
          <.link navigate={~p"/admin/dashboard"} class="flex items-center space-x-2 hover:underline"><Heroicons.pencil class="w-5 h-5"/><span>Resources</span></.link>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.star class="w-5 h-5"/><span>Categories</span></a>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.book_open class="w-5 h-5"/><span>Courses</span></a>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.calendar class="w-5 h-5"/><span>Scholar Years</span></a>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.microphone class="w-5 h-5"/><span>Languages</span></a>
          <.link navigate={~p"/admin/dashboard/concepts"} class="flex items-center space-x-2 hover:underline"><Heroicons.light_bulb class="w-5 h-5"/><span>Concepts</span></.link>
          <.link navigate={~p"/admin/dashboard/relations"} class="flex items-center space-x-2 hover:underline"><Heroicons.link class="w-5 h-5"/><span>Relations</span></.link>
          <a href="#" class="flex items-center space-x-2 hover:underline"><Heroicons.academic_cap class="w-5 h-5"/><span>Curriculum</span></a>
          <.link navigate={~p"/admin/dashboard/triples"} class="flex items-center space-x-2 hover:underline"><Heroicons.cube class="w-5 h-5"/><span>Triples</span></.link>
        </nav>
      </aside>

      <!-- Conteúdo principal -->
      <main class="flex-1 bg-[#ECEFF9] p-10 overflow-y-auto">
        <div class="overflow-x-auto shadow rounded-b">
          <!-- Cabeçalho -->
          <div class="flex justify-between items-center text-white px-6 py-4 rounded-t-md shadow" style="background-color: #657094;">
            <h2 class="text-lg font-semibold">Relations</h2>
            <div class="flex items-center space-x-4">
              <!-- Botão Filter -->
              <button class="flex items-center bg-gray-200 text-black font-medium px-4 py-2 rounded hover:bg-[#cbd0ea] transition">
                <Heroicons.bars_3 mini class="w-5 h-5 mr-1" />
                <span>Filter</span>
              </button>

              <!-- Botão Add Relation -->
              <button
                class="flex items-center bg-[#1F9149] hover:bg-[#18793B] text-white px-4 py-2 rounded transition"
              >
                <Heroicons.plus_circle mini class="w-5 h-5 mr-1" />
                <span>Add Relation</span>
              </button>
            </div>
          </div>

          <!-- Tabela -->
          <table class="w-full bg-white table-auto text-left">
            <thead style="background-color: #dbe1f5;">
              <tr class="text-gray-700">
                <th class="p-3">Relation</th>
                <th class="p-3 text-center">Actions</th>
              </tr>
            </thead>
            <tbody>
              <%= for relacao <- @relacoes do %>
                <tr class="border-b hover:bg-gray-100 transition">
                  <td class="p-3 font-medium"><%= relacao.nome %></td>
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
                      phx-value-id={relacao.id}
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

          <!-- Paginação -->
          <div class="flex justify-between items-center p-4 bg-white border-t rounded-b-md">
            <button class="px-3 py-1 bg-gray-200 rounded hover:bg-gray-300 transition">&lt; Prev</button>
            <div class="space-x-2">
              <button class="px-3 py-1 bg-gray-200 rounded hover:bg-gray-300">1</button>
              <button class="px-3 py-1 bg-gray-200 rounded hover:bg-gray-300">2</button>
              <button class="px-3 py-1 bg-gray-200 rounded hover:bg-gray-300">3</button>
            </div>
            <button class="px-3 py-1 bg-gray-200 rounded hover:bg-gray-300 transition">Next &gt;</button>
          </div>
        </div>
      </main>
    </div>
    """
  end
end
