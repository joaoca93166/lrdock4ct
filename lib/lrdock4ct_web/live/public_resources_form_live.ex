defmodule Lrdock4ctWeb.PublicResourcesLiveForm do
  use Lrdock4ctWeb, :live_view

  def mount(_params, session, socket) do
    admin_name = Map.get(session, "admin_username")

    {:ok,
     socket
     |> assign(:admin_name, admin_name)
     |> assign(:page_title, "New Learning Resource")}
  end

  def render(assigns) do
    ~H"""
    <style>
      [x-cloak] { display: none !important; }
    </style>

    <div class="min-h-screen bg-[#f4f5fb]">
      <main class="p-8">
        <div style="background-color:rgb(255, 255, 255);" class="space-y-6 text-black justify-center px-6 py-10 items-center rounded-t-md shadow">
          <div>
            <h1 class="text-3xl font-bold text-center">New Learning Resource</h1>
          </div>
          <div>
            <p class="text-center mt-2">Please provide us with all the information needed about the resource you want to add</p>
          </div>
          <div class="flex justify-center mt-6">
            <button class="flex items-center hover:bg-green-700 text-white px-4 py-2 rounded transition" style="background-color: #1F9149;">Upload cover image</button>
          </div>
        </div>

        <!-- Placeholder image -->
        <div class="mt-4 flex justify-center">
          <div class="w-[80%] h-64 bg-gray-300 flex items-center justify-center">
            <svg xmlns="http://www.w3.org/2000/svg" class="h-16 w-16 text-gray-500" viewBox="0 0 24 24" fill="currentColor">
              <path d="M12 5a7 7 0 1 1 0 14a7 7 0 0 1 0-14Zm0-3a10 10 0 1 0 0 20a10 10 0 0 0 0-20Zm1 10.586L16.95 8.636l1.414 1.414L13 15.414l-4.95-4.95L9.464 9.05L13 12.586Z"/>
            </svg>
          </div>
        </div>

        <!-- Form ADICIONAR MARGEM -->
        <form class="bg-[#f4f5fb]">
          <table class="table-auto w-full border border-gray-300 text-sm">
            <tbody>
              <tr>
                <td class="p-2 font-semibold">Title</td>
                <td class="p-2">
                  <input type="text" name="title" class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Description</td>
                <td class="p-2">
                  <textarea type="text" name="Description" class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Categories</td>
                <td class="p-2">
                  <!-- Dropdown com múltiplas opções -->
                  <div id="dropdown-categories" phx-update="ignore">
                    <div x-data="{ open: false }" class="relative inline-block text-left">
                      <!-- Botão -->
                      <button type="button" @click="open = !open"
                        class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        Select Options
                        <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                          <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                        </svg>
                      </button>

                      <!-- Dropdown -->
                      <div x-show="open"
                           x-cloak
                           @click.outside="open = false"
                           x-transition
                           class="mt-2 w-48 bg-white border rounded shadow z-10">
                        <form class="p-2 space-y-2 text-sm">
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 1" />
                            <span>Option 1</span>
                          </label>
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 2" />
                            <span>Option 2</span>
                          </label>
                        </form>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Subjects</td>
                <td class="p-2">
                  <!-- Dropdown com múltiplas opções -->
                  <div id="dropdown-subjects" phx-update="ignore">
                    <div x-data="{ open: false }" class="relative inline-block text-left">
                      <!-- Botão -->
                      <button type="button" @click="open = !open"
                              class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        Select Options
                        <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                          <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                        </svg>
                      </button>

                      <!-- Dropdown -->
                      <div x-show="open"
                           x-cloak
                           @click.outside="open = false"
                           x-transition
                           class="mt-2 w-48 bg-white border rounded shadow z-10">
                        <form class="p-2 space-y-2 text-sm">
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 1" />
                            <span>Option 1</span>
                          </label>
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 2" />
                            <span>Option 2</span>
                          </label>
                        </form>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Languages</td>
                <td class="p-2">
                  <!-- Dropdown com múltiplas opções -->
                  <div id="dropdown-languages" phx-update="ignore">
                    <div x-data="{ open: false }" class="relative inline-block text-left">
                      <!-- Botão -->
                      <button type="button" @click="open = !open"
                              class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        Select Options
                        <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                          <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                        </svg>
                      </button>

                      <!-- Dropdown -->
                      <div x-show="open"
                           x-cloak
                           @click.outside="open = false"
                           x-transition
                           class="mt-2 w-48 bg-white border rounded shadow z-10">
                        <form class="p-2 space-y-2 text-sm">
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 1" />
                            <span>Option 1</span>
                          </label>
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 2" />
                            <span>Option 2</span>
                          </label>
                        </form>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Scholar Years</td>
                <td class="p-2">
                  <!-- Dropdown com múltiplas opções -->
                  <div id="dropdown-years" phx-update="ignore">
                    <div x-data="{ open: false }" class="relative inline-block text-left">
                      <!-- Botão -->
                      <button type="button" @click="open = !open"
                              class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                        Select Options
                        <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                          <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                        </svg>
                      </button>

                      <!-- Dropdown -->
                      <div x-show="open"
                           x-cloak
                           @click.outside="open = false"
                           x-transition
                           class="mt-2 w-48 bg-white border rounded shadow z-10">
                        <form class="p-2 space-y-2 text-sm">
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 1" />
                            <span>Option 1</span>
                          </label>
                          <label class="flex items-center space-x-2">
                            <input type="checkbox" name="category[]" value="Option 2" />
                            <span>Option 2</span>
                          </label>
                        </form>
                      </div>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Materials</td>
                <td class="p-2">
                  <textarea type="text" name="materials" class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Requirements</td>
                <td class="p-2">
                  <textarea type="text" name="requirements" class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Learning Objective</td>
                <td class="p-2">
                  <textarea type="text" name="objective" class="w-full border rounded px-2 py-1" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Type</td>
                <td class="p-2">
                  <div id="dropdown-type" x-data="{ open: false, selected: '' }" phx-update="ignore" class="relative inline-block text-left">
                    <!-- Botão -->
                    <button @click="open = !open"
                            type="button"
                            class="inline-flex justify-between w-48 rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-sm font-medium text-gray-700 hover:bg-gray-50">
                      <span x-text="selected || 'Select Type'"></span>
                      <svg class="-mr-1 ml-2 h-5 w-5" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M5.23 7.21a.75.75 0 011.06.02L10 11.293l3.71-4.063a.75.75 0 011.08 1.04l-4.25 4.667a.75.75 0 01-1.08 0L5.21 8.27a.75.75 0 01.02-1.06z" clip-rule="evenodd" />
                      </svg>
                    </button>

                    <!-- Dropdown -->
                    <div x-show="open"
                        x-cloak
                        @click.outside="open = false"
                        x-transition
                        class="mt-2 w-48 bg-white border rounded border-black shadow z-10">
                      <form class="p-2 space-y-2 text-sm">
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="Type" value="Plugged" @change="selected = 'Plugged'; open = false" />
                          <span>Plugged</span>
                        </label>
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="Type" value="Unplugged" @change="selected = 'Unplugged'; open = false" />
                          <span>Unplugged</span>
                        </label>
                        <label class="flex items-center space-x-2">
                          <input type="radio" name="Type" value="Both" @change="selected = 'Both'; open = false" />
                          <span>Both</span>
                        </label>
                      </form>
                    </div>
                  </div>
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Usage Rules</td>
                <td class="p-2">
                  <textarea type="text" name="usage rules" class="w-full border rounded px-2 py-4" />
                </td>
              </tr>

              <tr>
                <td class="p-2 font-semibold">Evaluation Method</td>
                <td class="p-2">
                  <textarea type="text" name="evaluation method" class="w-full border rounded px-2 py-4" />
                </td>
              </tr>
              <tr>
                <td class="p-2 font-semibold">Age</td>
                <td class="p-2">
                  <div class="flex gap-6">
                    <div class="flex items-center gap-2">
                      <label for="min_age" class="text-sm font-medium">Mínima</label>
                      <select name="min_age" id="min_age" class="rounded-md border border-gray-300 shadow-s pl-2 pr-8 h-8 w-24 gap-2 text-sm bg-white">
                        <%= for age <- 3..30 do %>
                          <option value={age}><%= age %></option>
                        <% end %>
                      </select>
                    </div>
                    <div class="flex items-center gap-2">
                      <label for="max_age" class="text-sm font-medium">Máxima</label>
                      <select name="max_age" id="max_age" class="rounded-md border border-gray-300 shadow-s pl-2 pr-8 h-8 w-24 gap-2 text-sm bg-white">
                        <option value="nao_aplicável">None</option>
                        <%= for age <- 3..30 do %>
                          <option value={age}><%= age %></option>
                        <% end %>
                      </select>
                    </div>
                  </div>
                </td>
              </tr>
            </tbody>
          </table>
        </form>
      </main>
    </div>
    """
  end
end
