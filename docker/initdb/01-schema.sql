-- Схема таблиць проєкту. Моделі Django оголошені як managed = False,
-- тому `migrate` самі ігрові таблиці не створює — це робить цей скрипт
-- під час першої ініціалізації порожнього тому MySQL.
-- Виконується в базі MYSQL_DATABASE (її задає образ mysql із .env).

CREATE TABLE IF NOT EXISTS users (
    id_user           INT AUTO_INCREMENT PRIMARY KEY,
    email             VARCHAR(255) NOT NULL,
    password_hash     VARCHAR(255) NOT NULL,
    firstname         VARCHAR(100) NULL,
    last_name         VARCHAR(100) NULL,
    date_of_birth     DATE NULL,
    date_registration DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS developers (
    id_dev       INT AUTO_INCREMENT PRIMARY KEY,
    name_dev     VARCHAR(255) NOT NULL,
    founded_year INT NULL,
    city_dev     VARCHAR(100) NULL,
    country_dev  VARCHAR(100) NULL,
    email        VARCHAR(255) NULL,
    website      VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS genre (
    id_genre     INT AUTO_INCREMENT PRIMARY KEY,
    name_genre   VARCHAR(100) NOT NULL,
    descriptions TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS platform (
    id_platform   INT AUTO_INCREMENT PRIMARY KEY,
    name_platform VARCHAR(100) NOT NULL,
    manufacturer  VARCHAR(100) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS games (
    id_game      INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    id_dev       INT NULL,
    file_size_gb DECIMAL(6,2) NULL,
    release_date DATE NULL,
    description  TEXT NULL,
    age_rating   VARCHAR(10) NULL,
    price        DECIMAL(10,2) NULL,
    official_url VARCHAR(500) NULL,
    image_url    VARCHAR(500) NULL,
    CONSTRAINT fk_games_dev FOREIGN KEY (id_dev) REFERENCES developers (id_dev) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS gamegenre (
    id_game  INT NOT NULL,
    id_genre INT NOT NULL,
    PRIMARY KEY (id_game, id_genre),
    CONSTRAINT fk_gg_game  FOREIGN KEY (id_game)  REFERENCES games (id_game)   ON DELETE CASCADE,
    CONSTRAINT fk_gg_genre FOREIGN KEY (id_genre) REFERENCES genre (id_genre)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS gameplatform (
    id_game     INT NOT NULL,
    id_platform INT NOT NULL,
    PRIMARY KEY (id_game, id_platform),
    CONSTRAINT fk_gp_game     FOREIGN KEY (id_game)     REFERENCES games (id_game)         ON DELETE CASCADE,
    CONSTRAINT fk_gp_platform FOREIGN KEY (id_platform) REFERENCES platform (id_platform)  ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS reviews (
    id_review   INT AUTO_INCREMENT PRIMARY KEY,
    id_user     INT NOT NULL,
    id_game     INT NOT NULL,
    rating      SMALLINT UNSIGNED NOT NULL,
    review_date DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    comment     TEXT NULL,
    CONSTRAINT uq_reviews_user_game UNIQUE (id_user, id_game),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT fk_reviews_user FOREIGN KEY (id_user) REFERENCES users (id_user) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_game FOREIGN KEY (id_game) REFERENCES games (id_game) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS wishlist (
    id_wishlist INT AUTO_INCREMENT PRIMARY KEY,
    id_user     INT NOT NULL,
    id_game     INT NOT NULL,
    note        VARCHAR(255) NULL,
    added_date  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT uq_wishlist_user_game UNIQUE (id_user, id_game),
    CONSTRAINT fk_wishlist_user FOREIGN KEY (id_user) REFERENCES users (id_user) ON DELETE CASCADE,
    CONSTRAINT fk_wishlist_game FOREIGN KEY (id_game) REFERENCES games (id_game) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
