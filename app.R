library(shiny)
library(bslib)
library(shinyjs)
library(jsonlite)
library(httr)

facultiesUI <- function(id) {
  ns <- NS(id)
  tagList(
    tags$style(
      HTML(
        "
      .flip-card-container {
        perspective: 1000px;
      }
      .flip-card {
        width: 260px;
        height: 360px;
        position: relative;
        transform-style:
        preserve-3d;
        transition: transform 0.8s;
        cursor: pointer;
      }
      .flip-card-container:hover .flip-card {
        transform: rotateY(180deg);
      }
      .flip-face {
        position: absolute;
        width: 100%;
        height: 100%;
        backface-visibility: hidden;
        border-radius: 12px;
        box-shadow: 0 6px 12px rgba(0,0,0,0.2);
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        background: rgba(255,255,255,0.2);
        padding: 12px;
        font-family: 'Arial', sans-serif;
        text-align: center;
        color: rgba(223,178,0,1);
      }
      .flip-front img {
        max-width: 100%;
        margin-bottom: 12px;
      }
      .flip-face h4 {
        font-family: 'HarryPotter', serif !important;
        color: rgba(223,178,0,1) !important;
      }
      .flip-back {
        transform: rotateY(180deg);
        font-size: 14px;
      }
      .faculty-grid {
        display: grid;
        grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
        gap: 20px;
        justify-items: center;
      }
    "
      )
    ),
    h2(class = "hp-subtitle", "Faculties"),
    br(),
    div(
      class = "faculty-grid",
      div(class = "flip-card-container", div(
        class = "flip-card",
        div(class = "flip-face flip-front", img(src = "Gryffindor.png")),
        div(
          class = "flip-face flip-back",
          h4("House information"),
          p("Founder: Godric Gryffindor"),
          p("Colours: Red & Gold"),
          p("Animal: Lion"),
          p("Traits: Bravery, Courage, Chivalry"),
          p("Ghost: Nearly Headless Nick"),
          p("Common room: Gryffindor Tower")
        )
      )),
      div(class = "flip-card-container", div(
        class = "flip-card",
        div(class = "flip-face flip-front", img(src = "Hufflepuff.png")),
        div(
          class = "flip-face flip-back",
          h4("House information"),
          p("Founder: Helga Hufflepuff"),
          p("Colours: Yellow & Black"),
          p("Animal: Badger"),
          p("Traits: Loyalty, Fairness, Hard work"),
          p("Ghost: Fat Friar"),
          p("Common room: Near the Kitchens")
        )
      )),
      div(class = "flip-card-container", div(
        class = "flip-card",
        div(class = "flip-face flip-front", img(src = "Ravenclaw.png")),
        div(
          class = "flip-face flip-back",
          h4("House information"),
          p("Founder: Rowena Ravenclaw"),
          p("Colours: Blue & Bronze"),
          p("Animal: Eagle"),
          p("Traits: Wit, Wisdom, Intelligence"),
          p("Ghost: Grey Lady"),
          p("Common room: Ravenclaw Tower")
        )
      )),
      div(class = "flip-card-container", div(
        class = "flip-card",
        div(class = "flip-face flip-front", img(src = "Slytherin.png")),
        div(
          class = "flip-face flip-back",
          h4("House information"),
          p("Founder: Salazar Slytherin"),
          p("Colours: Green & Silver"),
          p("Animal: Serpent"),
          p("Traits: Cunning, Ambition, Resourcefulness"),
          p("Ghost: Bloody Baron"),
          p("Common room: Slytherin Dungeon")
        )
      ))
    )
  )
}

membersUI <- function(id) {
  div(
    id = "members_overlay",
    class = "members-overlay",
    style = "display: none;",
    div(
      class = "overlay-header",
      div(
        style = "flex-grow: 1; display: flex; justify-content: center;",
        textInput(
          "search_members",
          label = NULL,
          placeholder = "Search characters...",
          width = "300px"
        )
      ),
      actionButton("close_members", "X", class = "close-btn")
    ),
    div(id = "members_cards", class = "cards-container", tabindex = "0", uiOutput("mem_cards_ui"))
  )
}

aboutUI <- function(id) {
  ns <- NS(id)
  div(
    class = "about-section",
    h2("About Hogwarts", class = "hp-title"),
    p(
      "Hogwarts School of Witchcraft and Wizardry, often shortened to Hogwarts, is the British wizarding school located in the Scottish Highlands."
    ),
    p(
      "Hogwarts was founded around 990 A.D. by four of the greatest wizards and witches of the age: Godric Gryffindor, Helga Hufflepuff, Rowena Ravenclaw, and Salazar Slytherin."
    ),
    p(
      "Term begins on 1 September. Students can reach Hogwarts via the Hogwarts Express, which left Platform 9¾ of London's King's Cross Station at 11 a.m. sharp."
    ),
    br(),
    h2("The Hogwarts School Song", class = "hp-title"),
    div(class = "anthem", p(
      HTML(
        "Hogwarts, Hogwarts, Hoggy Warty Hogwarts,
        <br>
        Teach us something please,
        <br>
        Whether we be old and bald,
        <br>
        Or young with scabby knees."
      )
    ), br(), p(
      HTML(
        "Our heads could do with filling,
        <br>
        With some interesting stuff,
        <br>
        For now they're bare and full of air,
        <br>
        Dead flies and bits of fluff,"
      )
    ), br(), p(
      HTML(
        "So teach us things worth knowing,
        <br>
        Bring back what we've forgot,
        <br>
        Just do your best, we'll do the rest,
        <br>
        And learn until our brains all rot."
      )
    ))
  )
}

ui <- page_fillable(
  theme = bs_theme(version = 5, bootswatch = "darkly"),
  useShinyjs(),
  
  tags$head(tags$script(
    HTML(
      "
      Shiny.addCustomMessageHandler('scrollTo', function(id) {
        document.getElementById(id).scrollIntoView({behavior: 'smooth'});
      });
    "
    )
  )),
  
  tags$style(
    HTML(
      "
    @font-face {
      font-family: 'HarryPotter';
      src: url('HarryPotter-ov4z.ttf') format('truetype');
    }
    body {
      background-color: black; margin: 0;
    }
    .center-container {
      display: flex;
      justify-content: center;
      align-items: center;
      height: 100vh;
    }
    .logo-container {
      position: relative;
      text-align: center;
    }
    .hogwarts-logo {
      max-width: 50%;
      height: auto;
      transition: filter 2s ease;
      display:block;
      margin: 0 auto;
    }
    .hogwarts-card {
      width: 80%;
      height: 80%;
      border-radius: 20px;
      box-shadow: 0 0 25px rgba(255,255,255,0.2);
    }
    .menu-overlay {
      position: absolute;
      width: 700px;
      top: 50%;
      left: 50%;
      transform: translate(-50%, -50%);
      opacity: 0;
      transition: opacity 2s ease;
      font-family: 'HarryPotter', serif;
      pointer-events: none;
    }
    .logo-container:hover .hogwarts-logo {
      filter: brightness(10%);
    }
    .logo-container:hover .menu-overlay {
      opacity: 1;
      pointer-events: auto;
    }
    .menu-overlay .card {
      background: rgba(10,10,10,0.85);
      border-radius: 12px;
      padding: 18px;
      box-shadow: 0 8px 30px rgba(0,0,0,0.6);
      border: 1px solid rgba(255,255,255,0.06);
    }
    .hp-navlink {
      font-family: 'HarryPotter', serif !important;
      color: rgba(223,178,0,1) !important;
      background: transparent !important;
      border: 1px solid rgba(255,255,255,0.06) !important;
      padding: 8px 16px !important;
      border-radius: 8px !important;
      transition: background-color 0.25s ease, color 0.25s ease;
      box-shadow: none !important;
      cursor: pointer; display: inline-block;
      margin: 5px;
      text-decoration: none !important;
    }
    .hp-navlink:hover {
      background-color: #7F0909 !important;
      color: #fff !important;
    }
    .about-section {
      max-width: 800px;
      margin: 0 auto;
      padding: 40px 20px;
      text-align: center;
      color: rgba(223,178,0,1);
      font-family: 'Arial', sans-serif;
    }
    .hp-title {
      font-family: 'HarryPotter', serif !important;
      color: rgba(223,178,0,1) !important;
      margin-bottom: 20px;
      text-shadow: -2px -2px 0 #000, 2px -2px 0 #000, -2px 2px 0 #000, 2px 2px 0 #000;
    }
    .hp-subtitle {
      font-family: 'HarryPotter', serif !important;
      color: rgba(223,178,0,1) !important;
      margin-top: 20px;
      text-align: center;
      text-shadow: -2px -2px 0 #000, 2px -2px 0 #000, -2px 2px 0 #000, 2px 2px 0 #000;
    }
    .members-overlay {
      position: fixed;
      top: 0;
      left: 0;
      width: 100vw;
      height: 100vh;
      background: rgba(0,0,0,0.98);
      color: #fff;
      z-index: 9999;
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: flex-start;
      overflow: hidden;
      padding: 20px;
    }
    .overlay-header {
      width: 100%;
      display: flex;
      justify-content: flex-end;
      padding: 10px;
      margin-bottom: 10px;
    }
    .close-btn {
      font-size: 24px;
      color: #fff;
      background: transparent;
      border: none;
      cursor: pointer;
      z-index: 10000;
    }
    .cards-container {
      width: 100%;
      height: calc(100vh - 80px);
      display: flex;
      flex-direction: row;
      overflow-x: auto;
      scroll-snap-type: x mandatory;
      gap: 30px;
      padding: 30px calc(50% - 140px); 
      justify-content: flex-start;
      align-items: center;
      scroll-behavior: smooth;
      box-sizing: border-box; 
    }
    
    .members-overlay,
    .cards-container {
      border: none !important;
      outline: none !important;
    }
    .character-card {
      flex: 0 0 auto;
      width: 280px;
      height: 80vh;
      min-height: 500px;
      border-radius: 15px;
      box-shadow: 0 6px 25px rgba(0,0,0,0.7);
      scroll-snap-align: center;
      transition: transform 0.3s, opacity 0.3s;
      background: linear-gradient(135deg, rgba(50,50,50,0.9) 0%, rgba(30,30,30,0.9) 100%);
      text-align: center;
      color: rgba(223,178,0,1);
      cursor: pointer;
      padding: 20px;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      border: 1px solid rgba(223,178,0,0.3);
      font-family: 'Arial', sans-serif;
    }
    .character-card img {
      width: 100%;
      height: 250px;
      object-fit: cover;
      border-radius: 10px;
      margin-bottom: 20px;
    }
    .character-card h5 {
      font-family: 'HarryPotter', serif;
      font-size: 1.6em;
      margin: 15px 0;
      color: rgba(223,178,0,1);
      text-shadow: -1px -1px 0 #000, 1px -1px 0 #000, -1px 1px 0 #000, 1px 1px 0 #000;
    }
    .character-card p {
      margin: 8px 0;
      font-size: 1em;
    }
    .character-card.active {
      transform: scale(1.05);
      opacity: 1;
      border: 3px solid gold;
      box-shadow: 0 0 30px rgba(223,178,0,0.5);
      z-index: 10;
    }
    .character-card.inactive {
      opacity: 0.5;
      transform: scale(0.9);
    }
    #search_members {
      font-family: 'HarryPotter', serif;
      color: rgba(223,178,0,1);
      background: rgba(255,255,255,0.1);
      border: 1px solid rgba(223,178,0,0.5);
      border-radius: 20px;
      padding: 8px 16px;
      font-size: 16px;
    }

    #search_members:focus {
      outline: none;
      box-shadow: 0 0 10px rgba(223,178,0,0.5);
      border-color: rgba(223,178,0,1);
    }

    #search_members::placeholder {
      color: rgba(223,178,0,0.7);
    }

    .overlay-header {
      width: 100%;
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding: 10px 20px;
      margin-bottom: 10px;
    }
  "
    )
  ),
  div(
    id = "home",
    class = "center-container",
    card(
      class = "hogwarts-card p-0 bg-dark",
      div(
        class = "logo-container",
        img(src = "Hogwarts-Crest.png", class = "hogwarts-logo"),
        div(class = "menu-overlay", card(card_body(
          h4("Welcome to Hogwarts"),
          p("Choose your path:"),
          div(
            class = "d-flex justify-content-center flex-wrap",
            actionLink("go_fac", "Faculties", class = "hp-navlink"),
            actionLink("go_mem", "Members", class = "hp-navlink"),
            actionLink("go_abt", "About", class = "hp-navlink")
          )
        )))
      ),
      h2(class = "hp-subtitle", "It does not do to dwell on dreams and forget to live.")
    )
  ),
  div(id = "faculties", facultiesUI("fac")),
  div(id = "about", aboutUI("abt")),
  membersUI("mem"),
  tags$script(
    HTML(
      "
    Shiny.addCustomMessageHandler('initScroll', function(id) {
      const container = document.getElementById(id);
      if(container){
        const updateActive = () => {
          const cards = container.querySelectorAll('.character-card');
          if(cards.length === 0) return;
          
          const containerRect = container.getBoundingClientRect();
          const containerCenter = containerRect.left + containerRect.width / 2;
  
          cards.forEach(card => {
            card.classList.remove('active');
            card.classList.add('inactive');
          });
  
          let closest = null;
          let closestDist = Infinity;
          
          cards.forEach(card => {
            const rect = card.getBoundingClientRect();
            const cardCenter = rect.left + rect.width / 2;
            const dist = Math.abs(containerCenter - cardCenter);
            
            if(dist < closestDist){
              closestDist = dist;
              closest = card;
            }
          });
  
          if(closest) {
            closest.classList.add('active');
            closest.classList.remove('inactive');
          }
        };
  
        setTimeout(() => {
          if (container.scrollTo) {
            container.scrollTo(0, 0);
          }
          updateActive();
        }, 100);
  
        container.addEventListener('scroll', updateActive);
      }
    });
    "
    )
  )
)
server <- function(input, output, session) {
  members_visible <- reactiveVal(FALSE)
  
  observeEvent(input$go_fac, {
    session$sendCustomMessage("scrollTo", "faculties")
  })
  
  observeEvent(input$go_mem, {
    shinyjs::show("members_overlay")
    members_visible(TRUE)
    updateTextInput(session, "search_members", value = "")
  })
  
  observeEvent(input$close_members, {
    shinyjs::hide("members_overlay")
    members_visible(FALSE)
  })
  
  observeEvent(input$go_abt, {
    session$sendCustomMessage("scrollTo", "about")
  })
  
  hp_data <- reactive({
    url <- "https://hp-api.onrender.com/api/characters"
    fromJSON(content(GET(url), "text", encoding = "UTF-8"))
  })
  
  filtered_data <- reactive({
    df <- hp_data()
    req(df)
    
    search_term <- tolower(input$search_members)
    
    if (is.null(search_term) || search_term == "") {
      return(df)
    }
    
    df[grepl(search_term, tolower(df$name)) |
         grepl(search_term, tolower(df$house)) |
         grepl(search_term, tolower(df$patronus)), ]
  })
  
  output$mem_cards_ui <- renderUI({
    df <- filtered_data()
    req(df)
    
    if (nrow(df) == 0) {
      return(
        div(style = "text-align: center; color: rgba(223,178,0,1); font-family: 'HarryPotter', serif; font-size: 24px;", "No characters found")
      )
    }
    
    cards <- lapply(seq_len(nrow(df)), function(i) {
      ch <- df[i, ]
      
      img_url <- if (!is.null(ch$image) && ch$image != "")
        as.character(ch$image)
      else
        "default.png"
      house_text <- if (!is.null(ch$house) && ch$house != "")
        paste0("House: ", ch$house)
      else
        "House: undefined"
      patronus_text <- if (!is.null(ch$patronus) &&
                           ch$patronus != "")
        paste("Patronus:", ch$patronus)
      else
        "Patronus: undefined"
      
      card_class <- if (i == 1)
        "character-card active"
      else
        "character-card inactive"
      
      div(
        class = card_class,
        img(
          src = img_url,
          width = "100%",
          style = "height:250px; object-fit:cover; border-radius:10px;"
        ),
        h5(as.character(ch$name)),
        p(house_text),
        p(patronus_text)
      )
    })
    
    do.call(tagList, cards)
  })
  
  observe({
    if (members_visible()) {
      shinyjs::delay(300, {
        session$sendCustomMessage("initScroll", "members_cards")
        shinyjs::delay(100, {
          runjs(
            "
            const container = document.getElementById('members_cards');
            if (container && container.scrollTo) {
              container.scrollTo(0, 0);
            }
          "
          )
        })
      })
    }
  })
  
  observeEvent(input$search_members, {
    if (members_visible()) {
      shinyjs::delay(300, {
        session$sendCustomMessage("initScroll", "members_cards")
        shinyjs::delay(100, {
          runjs(
            "
            const container = document.getElementById('members_cards');
            if (container && container.scrollTo) {
              container.scrollTo(0, 0);
            }
          "
          )
        })
      })
    }
  })
}

shinyApp(ui, server)