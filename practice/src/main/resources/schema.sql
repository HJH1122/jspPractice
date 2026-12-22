CREATE TABLE IF NOT EXISTS cms_category (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL,
    parent_id BIGINT REFERENCES cms_category(id) ON DELETE SET NULL,
    description TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_category_slug_unique
    ON cms_category (LOWER(slug));
CREATE INDEX IF NOT EXISTS idx_cms_category_parent_id
    ON cms_category(parent_id);

ALTER TABLE IF EXISTS cms_post
    ADD COLUMN IF NOT EXISTS category_id BIGINT REFERENCES cms_category(id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS cms_tag (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_tag_slug_unique
    ON cms_tag (LOWER(slug));

CREATE TABLE IF NOT EXISTS cms_post_tag (
    post_id BIGINT NOT NULL REFERENCES cms_post(id) ON DELETE CASCADE,
    tag_id BIGINT NOT NULL REFERENCES cms_tag(id) ON DELETE CASCADE,
    PRIMARY KEY (post_id, tag_id)
);

CREATE TABLE IF NOT EXISTS cms_comment (
    id BIGSERIAL PRIMARY KEY,
    post_id BIGINT NOT NULL,
    author VARCHAR(100) NOT NULL,
    post_title VARCHAR(255),
    content TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'approved',
    report_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cms_comment ALTER COLUMN status SET DEFAULT 'approved';
UPDATE cms_comment SET status = 'approved' WHERE status = 'pending';

CREATE TABLE IF NOT EXISTS cms_comment_report (
    id BIGSERIAL PRIMARY KEY,
    comment_id BIGINT NOT NULL REFERENCES cms_comment(id) ON DELETE CASCADE,
    reason VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_cms_comment_post_id ON cms_comment(post_id);
CREATE INDEX IF NOT EXISTS idx_cms_comment_status ON cms_comment(status);
CREATE INDEX IF NOT EXISTS idx_cms_comment_created_at ON cms_comment(created_at);
CREATE INDEX IF NOT EXISTS idx_cms_comment_report_comment_id ON cms_comment_report(comment_id);

CREATE TABLE IF NOT EXISTS cms_admin_notification_settings (
    username VARCHAR(255) PRIMARY KEY,
    comment_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    publishing_notifications BOOLEAN NOT NULL DEFAULT TRUE,
    media_notifications BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cms_admin_system_settings (
    id SMALLINT PRIMARY KEY CHECK (id = 1),
    system_name VARCHAR(100) NOT NULL DEFAULT 'Practice CMS',
    default_language VARCHAR(10) NOT NULL DEFAULT 'ko-KR',
    default_timezone VARCHAR(50) NOT NULL DEFAULT 'Asia/Seoul',
    max_upload_size_mb INTEGER NOT NULL DEFAULT 50,
    allowed_upload_extensions TEXT NOT NULL DEFAULT 'jpg,jpeg,png,gif,webp,svg,mp4,webm,mov,avi,pdf,doc,docx,xls,xlsx,ppt,pptx,txt',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cms_admin_system_settings
    ADD COLUMN IF NOT EXISTS max_upload_size_mb INTEGER NOT NULL DEFAULT 50;
ALTER TABLE cms_admin_system_settings
    ADD COLUMN IF NOT EXISTS allowed_upload_extensions TEXT NOT NULL DEFAULT 'jpg,jpeg,png,gif,webp,svg,mp4,webm,mov,avi,pdf,doc,docx,xls,xlsx,ppt,pptx,txt';

INSERT INTO cms_admin_system_settings (
    id, system_name, default_language, default_timezone, max_upload_size_mb, allowed_upload_extensions
)
VALUES (
    1, 'Practice CMS', 'ko-KR', 'Asia/Seoul', 50,
    'jpg,jpeg,png,gif,webp,svg,mp4,webm,mov,avi,pdf,doc,docx,xls,xlsx,ppt,pptx,txt'
)
ON CONFLICT (id) DO NOTHING;

CREATE TABLE IF NOT EXISTS cms_site (
    site_id VARCHAR(50) PRIMARY KEY,
    site_name VARCHAR(100) NOT NULL,
    site_url VARCHAR(500) NOT NULL DEFAULT '',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cms_site
    ADD COLUMN IF NOT EXISTS tagline VARCHAR(160) NOT NULL DEFAULT '';
ALTER TABLE cms_site
    ADD COLUMN IF NOT EXISTS language VARCHAR(10) NOT NULL DEFAULT 'ko-KR';
ALTER TABLE cms_site
    ADD COLUMN IF NOT EXISTS time_zone VARCHAR(50) NOT NULL DEFAULT 'Asia/Seoul';
ALTER TABLE cms_site
    ADD COLUMN IF NOT EXISTS logo_url VARCHAR(500) NOT NULL DEFAULT '';
ALTER TABLE cms_site
    ADD COLUMN IF NOT EXISTS favicon_url VARCHAR(500) NOT NULL DEFAULT '';

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_site_single_default
    ON cms_site (is_default)
    WHERE is_default = TRUE;

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_site_site_url_unique
    ON cms_site (LOWER(BTRIM(site_url)))
    WHERE site_url <> '';

INSERT INTO cms_site (site_id, site_name, site_url, status, is_default)
VALUES ('default', 'Practice CMS 기본 사이트', '', 'ACTIVE', TRUE)
ON CONFLICT (site_id) DO NOTHING;

ALTER TABLE IF EXISTS cms_page
    ADD COLUMN IF NOT EXISTS site_id VARCHAR(50) NOT NULL DEFAULT 'default';
ALTER TABLE IF EXISTS cms_post
    ADD COLUMN IF NOT EXISTS site_id VARCHAR(50) NOT NULL DEFAULT 'default';
ALTER TABLE IF EXISTS cms_media
    ADD COLUMN IF NOT EXISTS site_id VARCHAR(50) NOT NULL DEFAULT 'default';

ALTER TABLE IF EXISTS cms_page
    DROP CONSTRAINT IF EXISTS fk_cms_page_site;
ALTER TABLE IF EXISTS cms_page
    ADD CONSTRAINT fk_cms_page_site
        FOREIGN KEY (site_id) REFERENCES cms_site(site_id) ON DELETE CASCADE;

ALTER TABLE IF EXISTS cms_post
    DROP CONSTRAINT IF EXISTS fk_cms_post_site;
ALTER TABLE IF EXISTS cms_post
    ADD CONSTRAINT fk_cms_post_site
        FOREIGN KEY (site_id) REFERENCES cms_site(site_id) ON DELETE CASCADE;

ALTER TABLE IF EXISTS cms_media
    DROP CONSTRAINT IF EXISTS fk_cms_media_site;
ALTER TABLE IF EXISTS cms_media
    ADD CONSTRAINT fk_cms_media_site
        FOREIGN KEY (site_id) REFERENCES cms_site(site_id) ON DELETE CASCADE;


CREATE TABLE IF NOT EXISTS cms_site_main_page_settings (
    site_id VARCHAR(50) NOT NULL DEFAULT 'default',
    banner_title TEXT NOT NULL DEFAULT '',
    banner_description TEXT NOT NULL DEFAULT '',
    banner_image_url TEXT NOT NULL DEFAULT '',
    button_link_type VARCHAR(20) NOT NULL DEFAULT 'PAGE',
    button_link_target TEXT NOT NULL DEFAULT '',
    section_order TEXT NOT NULL DEFAULT 'FEATURED_PAGE,FEATURED_POSTS,RECENT_POSTS',
    visible_sections TEXT NOT NULL DEFAULT 'FEATURED_PAGE,FEATURED_POSTS,RECENT_POSTS',
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cms_site_main_page_settings
    ADD COLUMN IF NOT EXISTS site_id VARCHAR(50);

UPDATE cms_site_main_page_settings
SET site_id = 'default'
WHERE site_id IS NULL;

ALTER TABLE cms_site_main_page_settings
    ALTER COLUMN site_id SET DEFAULT 'default';

ALTER TABLE cms_site_main_page_settings
    ALTER COLUMN site_id SET NOT NULL;

ALTER TABLE cms_site_main_page_settings
    DROP CONSTRAINT IF EXISTS cms_site_main_page_settings_pkey;

ALTER TABLE cms_site_main_page_settings
    DROP COLUMN IF EXISTS singleton_id;

ALTER TABLE cms_site_main_page_settings
    ADD CONSTRAINT cms_site_main_page_settings_pkey PRIMARY KEY (site_id);

ALTER TABLE cms_site_main_page_settings
    DROP CONSTRAINT IF EXISTS fk_cms_site_main_page_settings_site;

ALTER TABLE cms_site_main_page_settings
    ADD CONSTRAINT fk_cms_site_main_page_settings_site
        FOREIGN KEY (site_id) REFERENCES cms_site(site_id) ON DELETE CASCADE;

ALTER TABLE cms_site_main_page_settings
    ADD COLUMN IF NOT EXISTS section_order TEXT NOT NULL DEFAULT 'FEATURED_PAGE,FEATURED_POSTS,RECENT_POSTS';

ALTER TABLE cms_site_main_page_settings
    ADD COLUMN IF NOT EXISTS button_link_target TEXT NOT NULL DEFAULT '';

ALTER TABLE cms_site_main_page_settings
    ADD COLUMN IF NOT EXISTS visible_sections TEXT NOT NULL DEFAULT 'FEATURED_PAGE,FEATURED_POSTS,RECENT_POSTS';

CREATE TABLE IF NOT EXISTS cms_site_menu (
    site_id VARCHAR(50) NOT NULL DEFAULT 'default',
    menu_id VARCHAR(50) PRIMARY KEY,
    menu_name VARCHAR(100) NOT NULL,
    parent_menu_id VARCHAR(50) REFERENCES cms_site_menu(menu_id) ON DELETE SET NULL,
    menu_type VARCHAR(20) NOT NULL DEFAULT 'PAGE' CHECK (menu_type IN ('PAGE', 'URL', 'GROUP')),
    page_id BIGINT,
    external_url VARCHAR(2000) NOT NULL DEFAULT '',
    display_pc BOOLEAN NOT NULL DEFAULT TRUE,
    display_mobile BOOLEAN NOT NULL DEFAULT TRUE,
    is_visible BOOLEAN NOT NULL DEFAULT TRUE,
    open_new_window BOOLEAN NOT NULL DEFAULT FALSE,
    display_order INTEGER NOT NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS cms_site_banner (
    banner_id BIGSERIAL PRIMARY KEY,
    site_id VARCHAR(50) NOT NULL REFERENCES cms_site(site_id) ON DELETE CASCADE,
    banner_name VARCHAR(100) NOT NULL,
    banner_position VARCHAR(20) NOT NULL CHECK (banner_position IN ('MAIN_TOP', 'MAIN_MIDDLE', 'MAIN_BOTTOM')),
    image_url VARCHAR(2000) NOT NULL,
    link_type VARCHAR(20) NOT NULL CHECK (link_type IN ('NONE', 'INTERNAL', 'EXTERNAL')),
    link_target VARCHAR(2000) NOT NULL DEFAULT '',
    start_date DATE,
    end_date DATE,
    display_order INTEGER NOT NULL CHECK (display_order > 0),
    is_visible BOOLEAN NOT NULL DEFAULT TRUE,
    description VARCHAR(2000) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_date IS NULL OR end_date IS NULL OR start_date <= end_date)
);

CREATE INDEX IF NOT EXISTS idx_cms_site_banner_site_order
    ON cms_site_banner (site_id, display_order, banner_id);

CREATE TABLE IF NOT EXISTS cms_site_popup (
    popup_id BIGSERIAL PRIMARY KEY,
    site_id VARCHAR(50) NOT NULL REFERENCES cms_site(site_id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    image_url VARCHAR(2000) NOT NULL DEFAULT '',
    content TEXT NOT NULL DEFAULT '',
    popup_type VARCHAR(20) NOT NULL DEFAULT 'LAYER' CHECK (popup_type IN ('LAYER', 'MODAL')),
    display_location VARCHAR(20) NOT NULL DEFAULT 'ALL' CHECK (display_location IN ('ALL', 'MAIN', 'PAGE')),
    page_id BIGINT,
    popup_width INTEGER NOT NULL DEFAULT 480 CHECK (popup_width BETWEEN 200 AND 2000),
    popup_height INTEGER NOT NULL DEFAULT 600 CHECK (popup_height BETWEEN 200 AND 2000),
    start_at TIMESTAMP,
    end_at TIMESTAMP,
    display_pc BOOLEAN NOT NULL DEFAULT TRUE,
    display_mobile BOOLEAN NOT NULL DEFAULT TRUE,
    is_visible BOOLEAN NOT NULL DEFAULT TRUE,
    dismiss_today BOOLEAN NOT NULL DEFAULT FALSE,
    show_close_button BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_at IS NULL OR end_at IS NULL OR start_at <= end_at)
);

ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS content TEXT NOT NULL DEFAULT '';
ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS popup_width INTEGER NOT NULL DEFAULT 480;
ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS popup_height INTEGER NOT NULL DEFAULT 600;
ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS page_id BIGINT;
ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS dismiss_today BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE cms_site_popup
    ADD COLUMN IF NOT EXISTS show_close_button BOOLEAN NOT NULL DEFAULT TRUE;

CREATE INDEX IF NOT EXISTS idx_cms_site_popup_site_created
    ON cms_site_popup (site_id, created_at DESC, popup_id DESC);

ALTER TABLE cms_site_menu
    ADD COLUMN IF NOT EXISTS site_id VARCHAR(50) NOT NULL DEFAULT 'default';

ALTER TABLE cms_site_menu
    DROP CONSTRAINT IF EXISTS fk_cms_site_menu_site;

ALTER TABLE cms_site_menu
    ADD CONSTRAINT fk_cms_site_menu_site
        FOREIGN KEY (site_id) REFERENCES cms_site(site_id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS idx_cms_site_menu_site_order
    ON cms_site_menu (site_id, parent_menu_id, display_order);

INSERT INTO cms_site_menu (
    site_id, menu_id, menu_name, parent_menu_id, menu_type, page_id, external_url,
    display_pc, display_mobile, is_visible, open_new_window, display_order
)
VALUES
    ('default', 'about', '회사소개', NULL, 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 1),
    ('default', 'greeting', '인사말', 'about', 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 2),
    ('default', 'history', '연혁', 'about', 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 3),
    ('default', 'location', '오시는 길', 'about', 'PAGE', NULL, '', TRUE, TRUE, FALSE, FALSE, 4),
    ('default', 'services', '서비스', NULL, 'GROUP', NULL, '', TRUE, TRUE, TRUE, FALSE, 5),
    ('default', 'services-intro', '서비스 소개', 'services', 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 6),
    ('default', 'notices', '공지사항', NULL, 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 7),
    ('default', 'contact', '문의하기', NULL, 'PAGE', NULL, '', TRUE, TRUE, TRUE, FALSE, 8)
ON CONFLICT (menu_id) DO NOTHING;

CREATE TABLE IF NOT EXISTS cms_visitor_event (
    event_id BIGSERIAL PRIMARY KEY,
    event_token UUID NOT NULL DEFAULT gen_random_uuid() UNIQUE,
    site_id VARCHAR(50) NOT NULL REFERENCES cms_site(site_id) ON DELETE CASCADE,
    visitor_key VARCHAR(36) NOT NULL,
    page_path VARCHAR(2000) NOT NULL,
    referrer_type VARCHAR(20) NOT NULL DEFAULT 'UNKNOWN',
    device_type VARCHAR(20) NOT NULL DEFAULT 'UNKNOWN',
    duration_seconds INTEGER,
    visited_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

ALTER TABLE cms_visitor_event
    ADD COLUMN IF NOT EXISTS event_token UUID NOT NULL DEFAULT gen_random_uuid();
ALTER TABLE cms_visitor_event
    ADD COLUMN IF NOT EXISTS duration_seconds INTEGER;
ALTER TABLE cms_visitor_event
    ADD COLUMN IF NOT EXISTS referrer_type VARCHAR(20) NOT NULL DEFAULT 'UNKNOWN';
ALTER TABLE cms_visitor_event
    ADD COLUMN IF NOT EXISTS device_type VARCHAR(20) NOT NULL DEFAULT 'UNKNOWN';

CREATE UNIQUE INDEX IF NOT EXISTS idx_cms_visitor_event_token
    ON cms_visitor_event (event_token);
CREATE INDEX IF NOT EXISTS idx_cms_visitor_event_site_visited
    ON cms_visitor_event (site_id, visited_at);
