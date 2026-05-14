-- Script para criar a estrutura do banco de dados no Supabase (SQL Editor)

-- 1. Tabela de Participantes
CREATE TABLE IF NOT EXISTS public.participants (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    name TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    active BOOLEAN DEFAULT TRUE
);

-- 2. Tabela da Escala (Hours)
CREATE TABLE IF NOT EXISTS public.schedule (
    hour INTEGER PRIMARY KEY CHECK (hour >= 0 AND hour <= 23),
    participant_ids UUID[] DEFAULT '{}',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Popular a tabela de horários inicialmente
INSERT INTO public.schedule (hour)
SELECT i FROM generate_series(0, 23) AS i
ON CONFLICT DO NOTHING;

-- 3. Tabela de Configurações (Settings)
CREATE TABLE IF NOT EXISTS public.settings (
    id TEXT PRIMARY KEY,
    data JSONB DEFAULT '{}'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Inserir configuração inicial
INSERT INTO public.settings (id, data) 
VALUES ('config', '{"eventDate": ""}'::jsonb)
ON CONFLICT DO NOTHING;

-- Configuracao de Realtime (Opcional - precisa ser habilitado no dashboard do Supabase para as tabelas)
-- No dashboard: Database -> Replication -> public -> Source tables -> toggle on (participants, schedule, settings)

-- Políticas de Segurança (RLS) - Exemplo básico: Leitura pública, Escrita para autenticados
ALTER TABLE public.participants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.schedule ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Leitura pública para participantes" ON public.participants FOR SELECT USING (true);
CREATE POLICY "Escrita para autenticados em participantes" ON public.participants FOR ALL USING (auth.role() = 'authenticated');

CREATE POLICY "Leitura pública para escala" ON public.schedule FOR SELECT USING (true);
CREATE POLICY "Escrita para autenticados na escala" ON public.schedule FOR ALL USING (auth.role() = 'authenticated');

CREATE POLICY "Leitura pública para configurações" ON public.settings FOR SELECT USING (true);
CREATE POLICY "Escrita para autenticados em configurações" ON public.settings FOR ALL USING (auth.role() = 'authenticated');
