# Hogwarts Shiny Application

## Краткое описание проекта

Hogwarts Shiny Application - это интерактивное веб-приложение, созданное с использованием R и фреймворка Shiny, которое предоставляет информацию о мире Гарри Поттера. Приложение включает три основных раздела: факультеты Хогвартса, персонажи вселенной и общая информация о школе.

## Инструкции по установке и запуску

### Предварительные требования

-   R (версия 4.0 или выше)
-   RStudio (рекомендуется)

### Установка зависимостей

``` r
install.packages(c("shiny", "bslib", "shinyjs", "jsonlite", "httr"))
```

### Запуск приложения

1.  Скопируйте весь код в файл

2.  Убедитесь, что в рабочей директории есть файлы:

    -   `app.R`
    -   `www/Hogwarts-Crest.png`
    -   `www/Gryffindor.png`
    -   `www/Hufflepuff.png`
    -   `www/Ravenclaw.png`
    -   `www/Slytherin.png`
    -   `www/HarryPotter-ov4z.ttf` (шрифт Harry Potter)

3.  Запустите приложение:

    ``` r
    shiny::runApp("app.R")
    ```

    или нажмите кнопку "Run App"" при использовании RStudio

## Процесс проектирования и разработки

### Этапы разработки

0.  **Макет приложения**: Набросок приложения на листке бумаги жиес
1.  **Базовая структура**: Настройка Shiny приложения с тематическим оформлением
2.  **Модуль факультетов**: Реализация flip-карточек с информацией о домах Хогвартса
3.  **Модуль персонажей**: Интеграция с Harry Potter API для получения данных
4.  **Поиск и фильтрация**: Добавление функциональности поиска персонажей
5.  **Анимации и интерактивность**: Реализация smooth scrolling и активных карточек

## Уникальные подходы и методологии

### 1. Предварительная загрузка данных

Использование HP API для предварительной загрузки информации о персонажах:

``` r
hp_data <- reactive({
  url <- "https://hp-api.onrender.com/api/characters"
  fromJSON(content(GET(url), "text", encoding = "UTF-8"))
})
```

При этом картинки персонажей подгружаются из веб-ресурсов в реальном времени.

### 2. CSS-анимации и 3D-трансформации

Создание интерактивных flip-карточек с pure CSS:

``` css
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
.flip-card-container:hover .flip-card {
  transform: rotateY(180deg);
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
```

### 3. Динамическое центрирование контента

Кастомный JavaScript для определения активной карточки, центрирования активной карточки и прочее:

``` javascript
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
};
```

### 4. Реактивное программирование

Использование Shiny reactivity для поиска и фильтрации:

``` r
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
```

## Компромиссы в разработке

### 1. Кастомный CSS vs. Готовые компоненты

-   **Выбор**: Кастомная реализация для полного контроля над дизайном
-   **Компромисс**: Больше времени на разработку и отладку

### 2. Client-side vs. Server-side рендеринг

-   **Выбор**: Server-side рендеринг карточек персонажей
-   **Компромисс**: Меньшая отзывчивость при большом количестве данных

## Известные проблемы и ограничения

### 1. Проблемы с центрированием карточек

-   Первая карточка иногда не центрируется и не может быть активной

### 2. Производительность при большом количестве карточек

-   Множественные DOM-элементы могут замедлять работу на слабых устройствах

### 3. Ограничения API

-   Некоторые персонажи могут не иметь изображений или полной информации
-   Требуется дополнительно загружать изображения с интернет-ресурсов

### 4. Кросс-браузерная совместимость

-   Некоторые CSS-свойства (scroll-snap) могут работать по-разному в разных браузерах
-   Интерфейс может требовать дополнительной адаптации для мобильных экранов

## Выбор технического стека

### Почему R и Shiny?

1.  **Знакомая среда**: Знаю только Shiny...
2.  **Сильная сторона R**: Богатая среда для обработки и работы с данными

### Почему bslib?

1.  **Современный дизайн**: Поддержка Bootstrap 5 и современных тем оформления
2.  **Гибкость**: Легкая кастомизация под тематику Harry Potter

### Почему кастомный CSS/JavaScript?

1.  **Уникальный дизайн**: Стандартные компоненты не подходили для тематического оформления
2.  **Интерактивные элементы**: Требовались специфические эффекты (flip-карточки)

Этот технический стек позволил создать баланс между скоростью разработки, качеством интерфейса и функциональностью, специфичной для тематики Гарри Поттера.
