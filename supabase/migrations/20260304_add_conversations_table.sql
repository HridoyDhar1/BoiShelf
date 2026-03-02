-- Conversations table for messaging feature

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  participants uuid[] not null,
  last_message text,
  last_updated timestamp with time zone default now(),
  book_id uuid references public.books(id) on delete set null,
  book_name text,
  created_at timestamp with time zone default now(),
  updated_at timestamp with time zone default now()
);

-- Messages table for storing individual messages
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  message_text text not null,
  created_at timestamp with time zone default now(),
  read_at timestamp with time zone
);

-- Add indexes for conversations
create index if not exists idx_conversations_participants on public.conversations using gin(participants);
create index if not exists idx_conversations_last_updated on public.conversations(last_updated);
create index if not exists idx_conversations_book_id on public.conversations(book_id);

-- Add indexes for messages
create index if not exists idx_messages_conversation_id on public.messages(conversation_id);
create index if not exists idx_messages_sender_id on public.messages(sender_id);
create index if not exists idx_messages_created_at on public.messages(created_at);

-- Enable RLS on both tables
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

-- RLS Policies for conversations
create policy "Users can view conversations they participate in"
  on public.conversations for select
  using (auth.uid() = any(participants));

create policy "Users can insert conversations"
  on public.conversations for insert
  with check (auth.uid() = any(participants));

create policy "Users can update conversations they participate in"
  on public.conversations for update
  using (auth.uid() = any(participants))
  with check (auth.uid() = any(participants));

-- RLS Policies for messages
create policy "Users can view messages in conversations they participate in"
  on public.messages for select
  using (
    exists (
      select 1 from conversations
      where conversations.id = messages.conversation_id
      and auth.uid() = any(conversations.participants)
    )
  );

create policy "Users can insert messages in conversations they participate in"
  on public.messages for insert
  with check (
    sender_id = auth.uid()
    and exists (
      select 1 from conversations
      where conversations.id = messages.conversation_id
      and auth.uid() = any(conversations.participants)
    )
  );
