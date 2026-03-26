export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "13.0.5"
  }
  public: {
    Tables: {
      complaints: {
        Row: {
          admin_notes: string | null
          comment: string | null
          complaint_type: Database["public"]["Enums"]["complaint_type"]
          country: string
          country_code: string | null
          created_at: string
          date_of_birth: string
          gender: string
          id: string
          image_url: string | null
          incident_date: string | null
          incident_time: string | null
          name: string
          phone: string
          state: string
          status: Database["public"]["Enums"]["complaint_status"]
          tracking_number: string | null
          updated_at: string
          video_url: string | null
        }
        Insert: {
          admin_notes?: string | null
          comment?: string | null
          complaint_type: Database["public"]["Enums"]["complaint_type"]
          country: string
          country_code?: string | null
          created_at?: string
          date_of_birth: string
          gender: string
          id?: string
          image_url?: string | null
          incident_date?: string | null
          incident_time?: string | null
          name: string
          phone: string
          state: string
          status?: Database["public"]["Enums"]["complaint_status"]
          tracking_number?: string | null
          updated_at?: string
          video_url?: string | null
        }
        Update: {
          admin_notes?: string | null
          comment?: string | null
          complaint_type?: Database["public"]["Enums"]["complaint_type"]
          country?: string
          country_code?: string | null
          created_at?: string
          date_of_birth?: string
          gender?: string
          id?: string
          image_url?: string | null
          incident_date?: string | null
          incident_time?: string | null
          name?: string
          phone?: string
          state?: string
          status?: Database["public"]["Enums"]["complaint_status"]
          tracking_number?: string | null
          updated_at?: string
          video_url?: string | null
        }
        Relationships: []
      }
      course_orders: {
        Row: {
          amount: number
          course_id: string
          created_at: string
          id: string
          order_status: string
          payment_status: string
          student_id: string
          updated_at: string
        }
        Insert: {
          amount: number
          course_id: string
          created_at?: string
          id?: string
          order_status?: string
          payment_status?: string
          student_id: string
          updated_at?: string
        }
        Update: {
          amount?: number
          course_id?: string
          created_at?: string
          id?: string
          order_status?: string
          payment_status?: string
          student_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "course_orders_course_id_fkey"
            columns: ["course_id"]
            isOneToOne: false
            referencedRelation: "courses"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "course_orders_student_id_fkey"
            columns: ["student_id"]
            isOneToOne: false
            referencedRelation: "students"
            referencedColumns: ["id"]
          },
        ]
      }
      courses: {
        Row: {
          course_type: string
          created_at: string
          description: string | null
          id: string
          is_active: boolean
          price: number
          thumbnail_url: string | null
          title: string
          updated_at: string
        }
        Insert: {
          course_type: string
          created_at?: string
          description?: string | null
          id?: string
          is_active?: boolean
          price?: number
          thumbnail_url?: string | null
          title: string
          updated_at?: string
        }
        Update: {
          course_type?: string
          created_at?: string
          description?: string | null
          id?: string
          is_active?: boolean
          price?: number
          thumbnail_url?: string | null
          title?: string
          updated_at?: string
        }
        Relationships: []
      }
      meeting_credentials: {
        Row: {
          additional_notes: string | null
          class_timings: string | null
          course_id: string
          created_at: string
          id: string
          meeting_id: string | null
          meeting_link: string | null
          meeting_password: string | null
          meeting_type: string
          sent_at: string | null
          student_id: string
          updated_at: string
        }
        Insert: {
          additional_notes?: string | null
          class_timings?: string | null
          course_id: string
          created_at?: string
          id?: string
          meeting_id?: string | null
          meeting_link?: string | null
          meeting_password?: string | null
          meeting_type?: string
          sent_at?: string | null
          student_id: string
          updated_at?: string
        }
        Update: {
          additional_notes?: string | null
          class_timings?: string | null
          course_id?: string
          created_at?: string
          id?: string
          meeting_id?: string | null
          meeting_link?: string | null
          meeting_password?: string | null
          meeting_type?: string
          sent_at?: string | null
          student_id?: string
          updated_at?: string
        }
        Relationships: []
      }
      redeem_codes: {
        Row: {
          amount: number
          code: string
          created_at: string
          id: string
          is_used: boolean
          updated_at: string
          used_at: string | null
          used_by: string | null
        }
        Insert: {
          amount?: number
          code: string
          created_at?: string
          id?: string
          is_used?: boolean
          updated_at?: string
          used_at?: string | null
          used_by?: string | null
        }
        Update: {
          amount?: number
          code?: string
          created_at?: string
          id?: string
          is_used?: boolean
          updated_at?: string
          used_at?: string | null
          used_by?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "redeem_codes_used_by_fkey"
            columns: ["used_by"]
            isOneToOne: false
            referencedRelation: "students"
            referencedColumns: ["id"]
          },
        ]
      }
      students: {
        Row: {
          country: string
          country_code: string | null
          created_at: string
          date_of_birth: string
          email: string
          first_name: string
          gender: string
          id: string
          is_blocked: boolean
          is_rejected: boolean
          last_name: string
          phone: string
          state: string
          updated_at: string
          user_id: string | null
        }
        Insert: {
          country: string
          country_code?: string | null
          created_at?: string
          date_of_birth: string
          email: string
          first_name: string
          gender: string
          id?: string
          is_blocked?: boolean
          is_rejected?: boolean
          last_name: string
          phone: string
          state: string
          updated_at?: string
          user_id?: string | null
        }
        Update: {
          country?: string
          country_code?: string | null
          created_at?: string
          date_of_birth?: string
          email?: string
          first_name?: string
          gender?: string
          id?: string
          is_blocked?: boolean
          is_rejected?: boolean
          last_name?: string
          phone?: string
          state?: string
          updated_at?: string
          user_id?: string | null
        }
        Relationships: []
      }
      user_roles: {
        Row: {
          created_at: string
          id: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Insert: {
          created_at?: string
          id?: string
          role: Database["public"]["Enums"]["app_role"]
          user_id: string
        }
        Update: {
          created_at?: string
          id?: string
          role?: Database["public"]["Enums"]["app_role"]
          user_id?: string
        }
        Relationships: []
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      create_order_with_code: {
        Args: { _course_id: string; _redeem_code?: string; _student_id: string }
        Returns: string
      }
      generate_tracking_number: { Args: never; Returns: string }
      has_role: {
        Args: {
          _role: Database["public"]["Enums"]["app_role"]
          _user_id: string
        }
        Returns: boolean
      }
    }
    Enums: {
      app_role: "admin" | "moderator" | "user"
      complaint_status: "pending" | "reviewed" | "resolved"
      complaint_type: "women_children" | "financial_fraud" | "other_cyber_crime"
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {
      app_role: ["admin", "moderator", "user"],
      complaint_status: ["pending", "reviewed", "resolved"],
      complaint_type: [
        "women_children",
        "financial_fraud",
        "other_cyber_crime",
      ],
    },
  },
} as const
