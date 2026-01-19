-- ИСПРАВЛЕНИЕ: Убираем рекурсию в политиках RLS
-- Выполните это в Supabase SQL Editor для исправления ошибки "infinite recursion"

-- Упрощаем политику просмотра диалогов, убирая рекурсивные проверки
DROP POLICY IF EXISTS "Users can view their conversations" ON public.conversations;

CREATE POLICY "Users can view their conversations"
ON public.conversations FOR SELECT
USING (
  -- Обычные диалоги (не группы, не поддержка)
  ((is_group = false OR is_group IS NULL) AND (is_support = false OR is_support IS NULL) AND (auth.uid() = buyer_id OR auth.uid() = seller_id))
  OR
  -- Диалоги поддержки
  (is_support = true AND auth.uid() = buyer_id)
  OR
  -- Группы - упрощённая проверка без рекурсии через group_members
  (is_group = true AND (auth.uid() = buyer_id OR auth.uid() = seller_id OR auth.uid() = created_by))
);

-- Упрощаем политику просмотра сообщений
DROP POLICY IF EXISTS "Users can view messages in their conversations" ON public.messages;

CREATE POLICY "Users can view messages in their conversations"
ON public.messages FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = conversation_id 
    AND (
      -- Обычные диалоги
      ((c.is_group = false OR c.is_group IS NULL) AND (c.is_support = false OR c.is_support IS NULL) AND (c.buyer_id = auth.uid() OR c.seller_id = auth.uid()))
      OR
      -- Диалоги поддержки
      (c.is_support = true AND c.buyer_id = auth.uid())
      OR
      -- Группы - упрощённая проверка
      (c.is_group = true AND (c.buyer_id = auth.uid() OR c.seller_id = auth.uid() OR c.created_by = auth.uid()))
    )
  )
);

-- Упрощаем политику отправки сообщений
DROP POLICY IF EXISTS "Users can send messages in their conversations" ON public.messages;

CREATE POLICY "Users can send messages in their conversations"
ON public.messages FOR INSERT
WITH CHECK (
  auth.uid() = sender_id AND
  EXISTS (
    SELECT 1 FROM public.conversations
    WHERE id = conversation_id
    AND (
      -- Обычные диалоги
      ((is_group = false OR is_group IS NULL) AND (is_support = false OR is_support IS NULL) AND (buyer_id = auth.uid() OR seller_id = auth.uid()))
      OR
      -- Диалоги поддержки
      (is_support = true AND buyer_id = auth.uid())
      OR
      -- Группы - упрощённая проверка
      (is_group = true AND (buyer_id = auth.uid() OR seller_id = auth.uid() OR created_by = auth.uid()))
    )
  )
);

-- Устанавливаем is_support = false для всех существующих диалогов
UPDATE public.conversations 
SET is_support = false 
WHERE is_support IS NULL;

