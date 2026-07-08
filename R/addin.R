#' AgentsView status panel addin
#'
#' Opens a small dashboard in the RStudio Viewer pane showing today's AI
#' coding agent spend, as reported by `agentsview usage statusline`. The
#' panel auto-refreshes on a configurable interval and supports the CLI's
#' `--agent`, `--offline` and `--no-sync` options.
#'
#' Registered as the "AgentsView Status" addin. Note that, like all Shiny
#' gadgets, it occupies the R console while open; press Close (or Escape) to
#' return to the console, or use the "AgentsView Status (console)" addin for
#' a one-shot readout.
#'
#' @return The last fetched status line (a list, see
#'   [agentsview_statusline()]), invisibly, when the gadget is closed.
#' @export
agentsview_addin <- function() {
  bin <- find_agentsview()

  ui <- miniPage(
    miniUI::gadgetTitleBar(
      "AgentsView \u2014 today's agent spend",
      left = NULL,
      right = miniUI::miniTitleBarButton("done", "Close", primary = TRUE)
    ),
    miniUI::miniContentPanel(
      padding = 15,
      shiny::uiOutput("status"),
      shiny::hr(),
      shiny::fluidRow(
        shiny::column(
          6,
          shiny::textInput(
            "agent", "Agent filter",
            value = "",
            placeholder = "e.g. claude, codex (blank = all)"
          )
        ),
        shiny::column(
          6,
          shiny::selectInput(
            "interval", "Auto-refresh",
            choices = c("Off" = "0", "15 s" = "15", "30 s" = "30",
                        "1 min" = "60", "5 min" = "300"),
            selected = "60"
          )
        )
      ),
      shiny::fluidRow(
        shiny::column(
          6,
          shiny::checkboxInput(
            "no_sync", "Skip on-demand sync (faster, may be stale)",
            value = FALSE
          ),
          shiny::checkboxInput(
            "offline", "Offline (fallback pricing only)",
            value = FALSE
          )
        ),
        shiny::column(
          6,
          shiny::actionButton("refresh", "Refresh now",
                              class = "btn-primary"),
          shiny::helpText("Option changes apply on the next refresh.")
        )
      )
    )
  )

  server <- function(input, output, session) {
    state <- shiny::reactiveVal(NULL)

    fetch <- function() {
      result <- tryCatch(
        agentsview_statusline(
          agent = input$agent,
          offline = isTRUE(input$offline),
          no_sync = isTRUE(input$no_sync),
          bin = bin
        ),
        error = function(e) {
          list(error = conditionMessage(e), fetched_at = Sys.time())
        }
      )
      state(result)
    }

    # Poll on the selected interval (and once immediately). Only the interval
    # selector is a reactive dependency here; the other inputs are read
    # inside fetch() via isolate() so that typing an agent name does not fire
    # a CLI call per keystroke.
    shiny::observe({
      interval <- suppressWarnings(as.numeric(input$interval))
      shiny::isolate(fetch())
      if (!is.na(interval) && interval > 0) {
        shiny::invalidateLater(interval * 1000, session)
      }
    })

    shiny::observeEvent(input$refresh, fetch())

    output$status <- shiny::renderUI({
      result <- state()
      if (is.null(result)) {
        return(shiny::div(style = "color: #888;", "Loading\u2026"))
      }

      updated <- shiny::div(
        style = "color: #888; font-size: 0.85em; margin-top: 6px;",
        "Updated ", format(result$fetched_at, "%H:%M:%S")
      )

      if (!is.null(result$error)) {
        return(shiny::div(
          shiny::div(
            style = paste0("color: #b52d30; white-space: pre-wrap; ",
                           "font-family: monospace; font-size: 0.9em;"),
            result$error
          ),
          updated
        ))
      }

      shiny::div(
        shiny::div(
          style = "font-size: 2.6em; font-weight: 600; line-height: 1.2;",
          result$cost
        ),
        shiny::div(
          style = "font-size: 1.1em; color: #555;",
          "spent today",
          if (!is.null(result$agent)) {
            shiny::span(
              style = paste0("background: #eef2f7; border-radius: 10px; ",
                             "padding: 2px 10px; margin-left: 6px; ",
                             "font-size: 0.85em;"),
              result$agent
            )
          } else {
            shiny::span(style = "margin-left: 6px; font-size: 0.85em;",
                        "(all agents)")
          }
        ),
        updated
      )
    })

    shiny::observeEvent(input$done, {
      shiny::stopApp(invisible(state()))
    })
  }

  runGadget(ui, server,
            viewer = shiny::paneViewer(minHeight = 350),
            stopOnCancel = FALSE)
}
