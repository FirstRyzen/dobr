-- MySQL schema for the project (Supabase-free)
-- Target: MySQL 8.0+ (uses CHECK constraints and expression defaults)
-- If your MySQL version does NOT support DEFAULT (UUID()),
-- remove those defaults and generate UUIDs in the app layer.

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ---------------------------------------------------------------------
-- AUTH USERS (replacement for auth.users)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  email VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  email_verified TINYINT(1) NOT NULL DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- PROFILES
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS profiles (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  full_name TEXT,
  phone VARCHAR(50),
  avatar_url TEXT,
  city VARCHAR(255) DEFAULT 'Москва',
  role VARCHAR(16) DEFAULT 'buyer',
  username VARCHAR(30),
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_profiles_user_id (user_id),
  UNIQUE KEY uq_profiles_username (username),
  CONSTRAINT fk_profiles_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT chk_profiles_role CHECK (role IN ('buyer', 'seller', 'admin')),
  CONSTRAINT chk_profiles_username CHECK (
    username IS NULL OR (
      CHAR_LENGTH(username) BETWEEN 3 AND 30
      AND username REGEXP '^[a-zA-Z0-9_-]+$'
    )
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- USER LISTINGS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_listings (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  price INT NOT NULL DEFAULT 0,
  price_type VARCHAR(32) DEFAULT 'fixed',
  category_slug VARCHAR(100) NOT NULL,
  subcategory VARCHAR(100),
  location VARCHAR(255) NOT NULL DEFAULT 'Москва',
  image_url TEXT,
  images JSON NOT NULL DEFAULT ('[]'),
  status VARCHAR(16) NOT NULL DEFAULT 'pending',
  views_count INT DEFAULT 0,
  favorites_count INT DEFAULT 0,
  phone_clicks_count INT DEFAULT 0,
  messages_count INT DEFAULT 0,
  phone VARCHAR(50),
  max_quantity INT DEFAULT 1,
  car_condition VARCHAR(8),
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  KEY idx_user_listings_user (user_id),
  KEY idx_user_listings_status (status),
  KEY idx_user_listings_category (category_slug),
  KEY idx_user_listings_created_at (created_at),
  CONSTRAINT fk_user_listings_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT chk_listings_status CHECK (status IN ('pending', 'active', 'inactive')),
  CONSTRAINT chk_listings_car_condition CHECK (
    car_condition IS NULL OR car_condition IN ('new', 'used')
  )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- FAVORITES
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS favorites (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  listing_id CHAR(36) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_favorites_user_listing (user_id, listing_id),
  KEY idx_favorites_user_id (user_id),
  KEY idx_favorites_listing_id (listing_id),
  CONSTRAINT fk_favorites_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_favorites_listing FOREIGN KEY (listing_id)
    REFERENCES user_listings(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- CART ITEMS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cart_items (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  user_id CHAR(36) NOT NULL,
  listing_id CHAR(36) NOT NULL,
  quantity INT DEFAULT 1,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_cart_items_user_listing (user_id, listing_id),
  KEY idx_cart_items_user_id (user_id),
  KEY idx_cart_items_listing_id (listing_id),
  CONSTRAINT fk_cart_items_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_cart_items_listing FOREIGN KEY (listing_id)
    REFERENCES user_listings(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- CONVERSATIONS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS conversations (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  buyer_id CHAR(36) NOT NULL,
  seller_id CHAR(36) NULL,
  listing_id CHAR(36) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  muted TINYINT(1) DEFAULT 0,
  is_group TINYINT(1) DEFAULT 0,
  group_name VARCHAR(255),
  group_avatar_url TEXT,
  created_by CHAR(36),
  is_support TINYINT(1) DEFAULT 0,
  regular_key VARCHAR(200)
    GENERATED ALWAYS AS (
      CASE
        WHEN is_group = 0 AND is_support = 0
          THEN CONCAT(buyer_id, ":", IFNULL(seller_id, ""), ":", IFNULL(listing_id, ""))
        ELSE NULL
      END
    ) STORED,
  KEY idx_conversations_buyer (buyer_id),
  KEY idx_conversations_seller (seller_id),
  KEY idx_conversations_listing (listing_id),
  KEY idx_conversations_is_group (is_group),
  KEY idx_conversations_is_support (is_support),
  UNIQUE KEY uq_conversations_regular (regular_key),
  CONSTRAINT fk_conversations_buyer FOREIGN KEY (buyer_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_conversations_seller FOREIGN KEY (seller_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_conversations_created_by FOREIGN KEY (created_by)
    REFERENCES users(id) ON DELETE SET NULL,
  CONSTRAINT fk_conversations_listing FOREIGN KEY (listing_id)
    REFERENCES user_listings(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- MESSAGES
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS messages (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  conversation_id CHAR(36) NOT NULL,
  sender_id CHAR(36) NOT NULL,
  content TEXT NOT NULL,
  `read` TINYINT(1) DEFAULT 0,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  KEY idx_messages_conversation (conversation_id),
  KEY idx_messages_created (created_at),
  CONSTRAINT fk_messages_conversation FOREIGN KEY (conversation_id)
    REFERENCES conversations(id) ON DELETE CASCADE,
  CONSTRAINT fk_messages_sender FOREIGN KEY (sender_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- GROUP MEMBERS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS group_members (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  group_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  role VARCHAR(16) DEFAULT 'member',
  joined_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_group_members (group_id, user_id),
  KEY idx_group_members_group (group_id),
  KEY idx_group_members_user (user_id),
  CONSTRAINT fk_group_members_group FOREIGN KEY (group_id)
    REFERENCES conversations(id) ON DELETE CASCADE,
  CONSTRAINT fk_group_members_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT chk_group_members_role CHECK (role IN ('admin', 'member'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- HIDDEN CONVERSATIONS
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS hidden_conversations (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  conversation_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  hidden_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_hidden_conversations (conversation_id, user_id),
  KEY idx_hidden_conversations_user (user_id),
  KEY idx_hidden_conversations_conversation (conversation_id),
  CONSTRAINT fk_hidden_conversations_conversation FOREIGN KEY (conversation_id)
    REFERENCES conversations(id) ON DELETE CASCADE,
  CONSTRAINT fk_hidden_conversations_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- FIAS TABLES (optional, used for city search)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fias_addrobj (
  aoid CHAR(36) NOT NULL PRIMARY KEY,
  formalname TEXT NOT NULL,
  regioncode VARCHAR(10),
  autocode VARCHAR(10),
  areacode VARCHAR(10),
  citycode VARCHAR(10),
  ctarcode VARCHAR(10),
  placecode VARCHAR(10),
  streetcode VARCHAR(10),
  extrcode VARCHAR(10),
  sextcode VARCHAR(10),
  offname TEXT,
  postalcode VARCHAR(20),
  ifnsfl VARCHAR(20),
  terrifnsfl VARCHAR(20),
  ifnsul VARCHAR(20),
  terrifnsul VARCHAR(20),
  okato VARCHAR(20),
  oktmo VARCHAR(20),
  updatedate DATE,
  shortname VARCHAR(50),
  aolevel INT,
  parentguid CHAR(36),
  aoguid CHAR(36) NOT NULL,
  previd VARCHAR(50),
  nextid VARCHAR(50),
  code VARCHAR(50),
  plaincode VARCHAR(50),
  actstatus INT,
  centstatus INT,
  operstatus INT,
  currstatus INT,
  startdate DATE,
  enddate DATE,
  normdoc CHAR(36),
  created_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_fias_addrobj_aoguid (aoguid),
  KEY idx_fias_addrobj_aolevel (aolevel),
  KEY idx_fias_addrobj_formalname (formalname(100)),
  KEY idx_fias_addrobj_parentguid (parentguid),
  KEY idx_fias_addrobj_actstatus (actstatus)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS fias_cities (
  id CHAR(36) NOT NULL PRIMARY KEY DEFAULT (UUID()),
  name VARCHAR(255) NOT NULL,
  shortname VARCHAR(50),
  regioncode VARCHAR(10),
  aoguid CHAR(36),
  parentguid CHAR(36),
  postalcode VARCHAR(20),
  okato VARCHAR(20),
  oktmo VARCHAR(20),
  aolevel INT,
  actstatus INT DEFAULT 1,
  created_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) DEFAULT CURRENT_TIMESTAMP(3)
    ON UPDATE CURRENT_TIMESTAMP(3),
  UNIQUE KEY uq_fias_cities_aoguid (aoguid),
  KEY idx_fias_cities_name (name),
  KEY idx_fias_cities_regioncode (regioncode),
  KEY idx_fias_cities_aolevel (aolevel)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------------------
-- OPTIONAL VIEW: users with emails (replacement for get_users_with_emails)
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW users_with_emails AS
SELECT
  p.user_id,
  p.full_name,
  p.phone,
  u.email,
  p.created_at
FROM profiles p
LEFT JOIN users u ON u.id = p.user_id
ORDER BY p.created_at DESC;
