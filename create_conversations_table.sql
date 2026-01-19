-- Создание таблицы conversations и связанных таблиц
-- Выполните этот SQL в Supabase Dashboard → SQL Editor

-- Создаем таблицу conversations, если её нет
CREATE TABLE IF NOT EXISTS public.conversations (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  buyer_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  seller_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  listing_id UUID REFERENCES public.user_listings(id) ON DELETE SET NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  muted BOOLEAN DEFAULT false,
  is_group BOOLEAN DEFAULT false,
  group_name TEXT,
  group_avatar_url TEXT,
  created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  UNIQUE(buyer_id, seller_id, listing_id)
);

-- Добавляем колонки для поддержки групп, если таблица уже существует, но колонок нет
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.tables WHERE table_schema = 'public' AND table_name = 'conversations') THEN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'conversations' AND column_name = 'is_group') THEN
      ALTER TABLE public.conversations ADD COLUMN is_group BOOLEAN DEFAULT false;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'conversations' AND column_name = 'group_name') THEN
      ALTER TABLE public.conversations ADD COLUMN group_name TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'conversations' AND column_name = 'group_avatar_url') THEN
      ALTER TABLE public.conversations ADD COLUMN group_avatar_url TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'public' AND table_name = 'conversations' AND column_name = 'created_by') THEN
      ALTER TABLE public.conversations ADD COLUMN created_by UUID REFERENCES auth.users(id) ON DELETE SET NULL;
    END IF;
    
    -- Удаляем старый unique constraint, если он существует
    ALTER TABLE public.conversations DROP CONSTRAINT IF EXISTS conversations_buyer_id_seller_id_listing_id_key;
    
    -- Создаем partial unique index для обычных (не групповых) чатов
    IF NOT EXISTS (SELECT 1 FROM pg_indexes WHERE indexname = 'conversations_regular_unique') THEN
      CREATE UNIQUE INDEX conversations_regular_unique 
      ON public.conversations(buyer_id, seller_id, listing_id) 
      WHERE is_group = false OR is_group IS NULL;
    END IF;
  END IF;
END $$;

-- Создаем таблицу messages, если её нет
CREATE TABLE IF NOT EXISTS public.messages (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  conversation_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
  sender_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  read BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Создаем таблицу group_members для групповых чатов (если её нет) - ДО создания политик
CREATE TABLE IF NOT EXISTS public.group_members (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  group_id UUID NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role TEXT DEFAULT 'member' CHECK (role IN ('admin', 'member')),
  joined_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(group_id, user_id)
);

-- Включаем RLS
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;

-- Удаляем старые политики (если есть)
DROP POLICY IF EXISTS "Users can view their conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can view their own conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can create conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can update their conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can update their own conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can delete their conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can delete their own conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users can view messages in their conversations" ON public.messages;
DROP POLICY IF EXISTS "Users can send messages in their conversations" ON public.messages;
DROP POLICY IF EXISTS "Users can delete their own messages" ON public.messages;
DROP POLICY IF EXISTS "Users can mark messages as read" ON public.messages;
DROP POLICY IF EXISTS "Users can view group members" ON public.group_members;
DROP POLICY IF EXISTS "Admins can add members to groups" ON public.group_members;
DROP POLICY IF EXISTS "Admins can remove members from groups" ON public.group_members;

-- Создаем политики для conversations (с поддержкой групп, без рекурсии)
-- Упрощенная версия: для групповых чатов проверяем только created_by, без проверки group_members
CREATE POLICY "Users can view their conversations"
ON public.conversations FOR SELECT
USING (
  -- Regular conversations
  ((is_group = false OR is_group IS NULL) AND (auth.uid() = buyer_id OR auth.uid() = seller_id))
  OR
  -- Group conversations: пользователь может видеть, если он создатель
  (is_group = true AND created_by = auth.uid())
);

CREATE POLICY "Users can create conversations"
ON public.conversations FOR INSERT
WITH CHECK (
  -- Regular conversations
  ((is_group = false OR is_group IS NULL) AND auth.uid() = buyer_id)
  OR
  -- Group conversations
  (is_group = true AND auth.uid() = created_by)
);

CREATE POLICY "Users can update their conversations"
ON public.conversations FOR UPDATE
USING (auth.uid() = buyer_id OR auth.uid() = seller_id);

CREATE POLICY "Users can mark messages as read"
ON public.messages FOR UPDATE
USING (
  EXISTS (
    SELECT 1 FROM public.conversations 
    WHERE id = messages.conversation_id 
    AND (buyer_id = auth.uid() OR seller_id = auth.uid())
  )
);

-- Создаем политики для messages (с поддержкой групп, без рекурсии)
CREATE POLICY "Users can view messages in their conversations"
ON public.messages FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = messages.conversation_id 
    AND (
      -- Regular conversations
      ((c.is_group = false OR c.is_group IS NULL) AND (c.buyer_id = auth.uid() OR c.seller_id = auth.uid()))
      OR
      -- Group conversations: упрощенная проверка через created_by
      (c.is_group = true AND c.created_by = auth.uid())
    )
  )
);

CREATE POLICY "Users can send messages in their conversations"
ON public.messages FOR INSERT
WITH CHECK (
  auth.uid() = sender_id
  AND EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = messages.conversation_id 
    AND (
      -- Regular conversations
      ((c.is_group = false OR c.is_group IS NULL) AND (c.buyer_id = auth.uid() OR c.seller_id = auth.uid()))
      OR
      -- Group conversations: упрощенная проверка через created_by
      (c.is_group = true AND c.created_by = auth.uid())
    )
  )
);

CREATE POLICY "Users can delete their own messages"
ON public.messages FOR DELETE
USING (auth.uid() = sender_id);

-- Создаем функцию для обновления updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- Создаем триггер для автоматического обновления updated_at
DROP TRIGGER IF EXISTS update_conversations_updated_at ON public.conversations;
CREATE TRIGGER update_conversations_updated_at
  BEFORE UPDATE ON public.conversations
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- Включаем realtime для messages
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    -- Проверяем, не добавлена ли таблица уже в публикацию
    IF NOT EXISTS (
      SELECT 1 FROM pg_publication_tables 
      WHERE pubname = 'supabase_realtime' 
      AND tablename = 'messages' 
      AND schemaname = 'public'
    ) THEN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
    END IF;
  END IF;
END $$;

-- Политики для group_members (без рекурсии)
-- Упрощенная политика: пользователь может видеть участников, если он создатель группы
-- или если он сам является участником (проверяем через user_id напрямую)
CREATE POLICY "Users can view group members"
ON public.group_members FOR SELECT
USING (
  -- Пользователь может видеть свою собственную запись
  user_id = auth.uid()
  OR
  -- Создатель группы может видеть всех участников
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = group_members.group_id 
    AND (c.is_group = true OR c.is_group IS NULL)
    AND c.created_by = auth.uid()
  )
);

-- Политика для добавления участников в группы
CREATE POLICY "Admins can add members to groups"
ON public.group_members FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = group_id
    AND (c.is_group = true OR c.is_group IS NULL)
    AND (
      -- Создатель может добавлять участников
      c.created_by = auth.uid()
      OR
      -- Администраторы группы могут добавлять участников
      EXISTS (
        SELECT 1 FROM public.group_members gm_admin
        WHERE gm_admin.group_id = c.id
        AND gm_admin.user_id = auth.uid()
        AND gm_admin.role = 'admin'
      )
    )
  )
);

-- Политика для удаления участников из групп
CREATE POLICY "Admins can remove members from groups"
ON public.group_members FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = group_id
    AND c.is_group = true
    AND (
      -- Создатель может удалять участников
      c.created_by = auth.uid()
      OR
      -- Администраторы группы могут удалять участников
      EXISTS (
        SELECT 1 FROM public.group_members gm_admin
        WHERE gm_admin.group_id = c.id
        AND gm_admin.user_id = auth.uid()
        AND gm_admin.role = 'admin'
      )
    )
  )
);

-- Создаем индексы для производительности
CREATE INDEX IF NOT EXISTS idx_conversations_buyer ON public.conversations(buyer_id);
CREATE INDEX IF NOT EXISTS idx_conversations_seller ON public.conversations(seller_id);
CREATE INDEX IF NOT EXISTS idx_conversations_listing ON public.conversations(listing_id);
CREATE INDEX IF NOT EXISTS idx_conversations_is_group ON public.conversations(is_group);
CREATE INDEX IF NOT EXISTS idx_messages_conversation ON public.messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_messages_created ON public.messages(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_group_members_group ON public.group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_group_members_user ON public.group_members(user_id);

-- Проверяем результат
SELECT 
  table_name, 
  column_name, 
  data_type 
FROM information_schema.columns 
WHERE table_schema = 'public' 
AND table_name IN ('conversations', 'messages')
ORDER BY table_name, ordinal_position;

