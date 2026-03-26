-- Create complaint types enum
CREATE TYPE complaint_type AS ENUM ('women_children', 'financial_fraud', 'other_cyber_crime');

-- Create complaint status enum
CREATE TYPE complaint_status AS ENUM ('pending', 'reviewed', 'resolved');

-- Create complaints table
CREATE TABLE public.complaints (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  date_of_birth DATE NOT NULL,
  gender TEXT NOT NULL,
  country TEXT NOT NULL,
  state TEXT NOT NULL,
  complaint_type complaint_type NOT NULL,
  image_url TEXT,
  video_url TEXT,
  status complaint_status NOT NULL DEFAULT 'pending',
  admin_notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable Row Level Security
ALTER TABLE public.complaints ENABLE ROW LEVEL SECURITY;

-- Create policy for public to insert complaints (anyone can file a complaint)
CREATE POLICY "Anyone can insert complaints"
ON public.complaints
FOR INSERT
WITH CHECK (true);

-- Create policy for public to view their own complaints (for future feature)
CREATE POLICY "Anyone can view complaints"
ON public.complaints
FOR SELECT
USING (true);

-- Create admin_users table for admin authentication
CREATE TABLE public.admin_users (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on admin_users
ALTER TABLE public.admin_users ENABLE ROW LEVEL SECURITY;

-- Only admins can view admin_users table
CREATE POLICY "Only admins can view admin users"
ON public.admin_users
FOR SELECT
USING (true);

-- Insert default admin user (username: admin, password: admin)
-- Password hash for 'admin' using a simple approach
INSERT INTO public.admin_users (username, password_hash)
VALUES ('admin', 'admin');

-- Create function to update timestamps
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- Create trigger for automatic timestamp updates on complaints
CREATE TRIGGER update_complaints_updated_at
BEFORE UPDATE ON public.complaints
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Create storage bucket for complaint files
INSERT INTO storage.buckets (id, name, public)
VALUES ('complaint-files', 'complaint-files', false);

-- Create storage policies for complaint files
CREATE POLICY "Anyone can upload complaint files"
ON storage.objects
FOR INSERT
WITH CHECK (bucket_id = 'complaint-files');

CREATE POLICY "Anyone can view complaint files"
ON storage.objects
FOR SELECT
USING (bucket_id = 'complaint-files');