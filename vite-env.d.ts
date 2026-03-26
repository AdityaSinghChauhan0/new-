import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { LogOut, FileText, Eye, Edit, Search, User, Phone, MapPin, Calendar, Clock, AlertCircle, CheckCircle, RefreshCw, Image, Video, Settings, Key, Lock, Plus, Trash2, BookOpen, Monitor, Building, DollarSign, ShoppingCart, MessageSquare, Users, Ban, XCircle, Shield, Send, Link as LinkIcon, Gift, Hash } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { Badge } from "@/components/ui/badge";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle, DialogFooter, DialogTrigger } from "@/components/ui/dialog";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { Label } from "@/components/ui/label";
import { Input } from "@/components/ui/input";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import logo from "@/assets/logo.png";

interface Complaint {
  id: string; name: string; phone: string; date_of_birth: string; gender: string; country: string; state: string;
  complaint_type: string; status: string; image_url: string | null; video_url: string | null;
  admin_notes: string | null; tracking_number: string | null; created_at: string;
  country_code?: string; incident_date?: string; incident_time?: string; comment?: string;
}

interface Course {
  id: string; title: string; description: string | null; price: number; course_type: string;
  thumbnail_url: string | null; is_active: boolean; created_at: string;
}

interface CourseOrder {
  id: string; student_id: string; course_id: string; order_status: string; payment_status: string;
  amount: number; created_at: string;
  students?: { first_name: string; last_name: string; email: string; phone: string };
  courses?: { title: string; course_type: string };
}

interface Student {
  id: string; first_name: string; last_name: string; email: string; phone: string;
  country_code?: string; gender: string; date_of_birth: string; country: string; state: string;
  is_blocked: boolean; is_rejected: boolean; created_at: string;
}

interface RedeemCode {
  id: string; code: string; amount: number; is_used: boolean;
  used_by: string | null; used_at: string | null; created_at: string;
}

import type { User as SupabaseUser, Session } from "@supabase/supabase-js";

const AdminDashboard = () => {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [user, setUser] = useState<SupabaseUser | null>(null);
  const [session, setSession] = useState<Session | null>(null);
  const [complaints, setComplaints] = useState<Complaint[]>([]);
  const [filteredComplaints, setFilteredComplaints] = useState<Complaint[]>([]);
  const [courses, setCourses] = useState<Course[]>([]);
  const [orders, setOrders] = useState<CourseOrder[]>([]);
  const [students, setStudents] = useState<Student[]>([]);
  const [redeemCodes, setRedeemCodes] = useState<RedeemCode[]>([]);
  const [selectedComplaint, setSelectedComplaint] = useState<Complaint | null>(null);
  const [viewDialogOpen, setViewDialogOpen] = useState(false);
  const [editDialogOpen, setEditDialogOpen] = useState(false);
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [courseDialogOpen, setCourseDialogOpen] = useState(false);
  const [editingCourse, setEditingCourse] = useState<Course | null>(null);
  const [newStatus, setNewStatus] = useState<'pending' | 'reviewed' | 'resolved'>('pending');
  const [adminNotes, setAdminNotes] = useState("");
  const [loading, setLoading] = useState(true);
  const [searchTerm, setSearchTerm] = useState("");
  const [statusFilter, setStatusFilter] = useState<string>("all");
  const [mainTab, setMainTab] = useState("complaints");

  const [passwordData, setPasswordData] = useState({ currentPassword: "", newPassword: "", confirmPassword: "" });
  const [courseData, setCourseData] = useState({ title: "", description: "", price: "", course_type: "online", thumbnail_url: "" });
  
  // Meeting credentials state
  const [meetingDialogOpen, setMeetingDialogOpen] = useState(false);
  const [selectedOrder, setSelectedOrder] = useState<CourseOrder | null>(null);
  const [meetingData, setMeetingData] = useState({
    meeting_type: "zoom",
    meeting_link: "",
    meeting_id: "",
    meeting_password: "",
    class_timings: "",
    additional_notes: ""
  });

  // Redeem code state
  const [redeemDialogOpen, setRedeemDialogOpen] = useState(false);
  const [redeemData, setRedeemData] = useState({ code: "", amount: "" });

  useEffect(() => {
    // Set up auth state listener
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (event, session) => {
        setSession(session);
        setUser(session?.user ?? null);
        
        if (!session) {
          navigate('/admin/login');
        }
      }
    );

    // Check for existing session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      setUser(session?.user ?? null);
      
      if (session) {
        // Verify admin role
        supabase.rpc('has_role', {
          _user_id: session.user.id,
          _role: 'admin'
        }).then(({ data: hasAdminRole }) => {
          if (!hasAdminRole) {
            supabase.auth.signOut();
            navigate('/admin/login');
          } else {
            fetchData();
          }
        });
      } else {
        navigate('/admin/login');
      }
    });

    return () => subscription.unsubscribe();
  }, [navigate]);

  useEffect(() => { filterComplaints(); }, [complaints, searchTerm, statusFilter]);

  const checkAuth = async () => {
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) {
      navigate('/admin/login');
      return;
    }
    
    const { data: hasAdminRole } = await supabase.rpc('has_role', {
      _user_id: session.user.id,
      _role: 'admin'
    });
    
    if (!hasAdminRole) {
      await supabase.auth.signOut();
      navigate('/admin/login');
    }
  };

  const fetchData = async () => {
    await Promise.all([fetchComplaints(), fetchCourses(), fetchOrders(), fetchStudents(), fetchRedeemCodes()]);
    setLoading(false);
  };

  const fetchComplaints = async () => {
    const { data } = await supabase.from('complaints').select('*').order('created_at', { ascending: false });
    if (data) setComplaints(data);
  };

  const fetchCourses = async () => {
    const { data } = await supabase.from('courses').select('*').order('created_at', { ascending: false });
    if (data) setCourses(data as Course[]);
  };

  const fetchOrders = async () => {
    const { data } = await supabase
      .from('course_orders')
      .select('*, students(first_name, last_name, email, phone), courses(title, course_type)')
      .order('created_at', { ascending: false });
    if (data) setOrders(data as unknown as CourseOrder[]);
  };

  const fetchStudents = async () => {
    const { data } = await supabase.from('students').select('*').order('created_at', { ascending: false });
    if (data) setStudents(data as Student[]);
  };

  const fetchRedeemCodes = async () => {
    const { data } = await supabase.from('redeem_codes').select('*').order('created_at', { ascending: false });
    if (data) setRedeemCodes(data as RedeemCode[]);
  };

  const filterComplaints = () => {
    let filtered = complaints;
    if (statusFilter !== "all") filtered = filtered.filter(c => c.status === statusFilter);
    if (searchTerm) filtered = filtered.filter(c => c.name.toLowerCase().includes(searchTerm.toLowerCase()) || c.tracking_number?.toLowerCase().includes(searchTerm.toLowerCase()));
    setFilteredComplaints(filtered);
  };

  const handleLogout = async () => { 
    await supabase.auth.signOut();
    navigate('/admin/login'); 
  };

  const handleUpdateComplaint = async () => {
    if (!selectedComplaint) return;
    const { error } = await supabase.from('complaints').update({ status: newStatus, admin_notes: adminNotes }).eq('id', selectedComplaint.id);
    if (!error) { 
      toast({ title: "Success", description: "Status updated" }); 
      setEditDialogOpen(false); 
      fetchComplaints(); 
    } else {
      toast({ title: "Error", description: "Failed to update status", variant: "destructive" });
    }
  };

  const handleDeleteComplaint = async (id: string) => {
    if (!confirm("Delete this complaint permanently?")) return;
    const { error } = await supabase.from('complaints').delete().eq('id', id);
    if (!error) {
      toast({ title: "Success", description: "Complaint deleted" });
      fetchComplaints();
    } else {
      toast({ title: "Error", description: "Failed to delete complaint", variant: "destructive" });
    }
  };

  const handleChangePassword = async () => {
    if (passwordData.newPassword !== passwordData.confirmPassword) { 
      toast({ title: "Error", description: "Passwords don't match", variant: "destructive" }); 
      return; 
    }
    
    const { error } = await supabase.auth.updateUser({
      password: passwordData.newPassword
    });
    
    if (error) {
      toast({ title: "Error", description: error.message, variant: "destructive" });
      return;
    }
    
    toast({ title: "Success", description: "Password changed" });
    setPasswordData({ currentPassword: "", newPassword: "", confirmPassword: "" });
  };

  const handleSaveCourse = async () => {
    if (!courseData.title || !courseData.price) { 
      toast({ title: "Error", description: "Fill title and price", variant: "destructive" }); 
      return; 
    }
    try {
      if (editingCourse) {
        await supabase.from("courses").update({ 
          title: courseData.title, 
          description: courseData.description || null, 
          price: parseFloat(courseData.price), 
          course_type: courseData.course_type, 
          thumbnail_url: courseData.thumbnail_url || null 
        }).eq("id", editingCourse.id);
      } else {
        await supabase.from("courses").insert({ 
          title: courseData.title, 
          description: courseData.description || null, 
          price: parseFloat(courseData.price), 
          course_type: courseData.course_type, 
          thumbnail_url: courseData.thumbnail_url || null 
        });
      }
      toast({ title: "Success", description: editingCourse ? "Course updated" : "Course created" });
      setCourseDialogOpen(false); 
      setEditingCourse(null); 
      setCourseData({ title: "", description: "", price: "", course_type: "online", thumbnail_url: "" }); 
      fetchCourses();
    } catch (e: any) { 
      toast({ title: "Error", description: e.message, variant: "destructive" }); 
    }
  };

  const handleDeleteCourse = async (id: string) => {
    if (!confirm("Delete this course?")) return;
    await supabase.from("courses").delete().eq("id", id);
    toast({ title: "Success", description: "Course deleted" }); 
    fetchCourses();
  };

  const handleUpdateOrder = async (orderId: string, orderStatus: string, paymentStatus: string) => {
    const { error } = await supabase.from('course_orders').update({ order_status: orderStatus, payment_status: paymentStatus }).eq('id', orderId);
    if (!error) { toast({ title: "Success", description: "Order updated" }); fetchOrders(); }
  };

  const handleDeleteStudent = async (id: string) => {
    if (!confirm("Delete this student permanently? This will also delete their orders.")) return;
    await supabase.from('course_orders').delete().eq('student_id', id);
    const { error } = await supabase.from('students').delete().eq('id', id);
    if (!error) {
      toast({ title: "Success", description: "Student deleted" });
      fetchStudents();
      fetchOrders();
    } else {
      toast({ title: "Error", description: "Failed to delete student", variant: "destructive" });
    }
  };

  const handleBlockStudent = async (id: string, block: boolean) => {
    const { error } = await supabase.from('students').update({ is_blocked: block }).eq('id', id);
    if (!error) {
      toast({ title: "Success", description: block ? "Student blocked" : "Student unblocked" });
      fetchStudents();
    }
  };

  const handleRejectStudent = async (id: string, reject: boolean) => {
    const { error } = await supabase.from('students').update({ is_rejected: reject }).eq('id', id);
    if (!error) {
      toast({ title: "Success", description: reject ? "Student rejected" : "Student approved" });
      fetchStudents();
    }
  };

  const handleAddRedeemCode = async () => {
    if (!redeemData.code || !redeemData.amount) {
      toast({ title: "Error", description: "Please fill code and amount", variant: "destructive" });
      return;
    }
    try {
      const { error } = await supabase.from('redeem_codes').insert({
        code: redeemData.code.toUpperCase(),
        amount: parseFloat(redeemData.amount)
      });
      if (error) throw error;
      toast({ title: "Success", description: "Redeem code created" });
      setRedeemDialogOpen(false);
      setRedeemData({ code: "", amount: "" });
      fetchRedeemCodes();
    } catch (e: any) {
      toast({ title: "Error", description: e.message, variant: "destructive" });
    }
  };

  const handleDeleteRedeemCode = async (id: string) => {
    if (!confirm("Delete this redeem code?")) return;
    const { error } = await supabase.from('redeem_codes').delete().eq('id', id);
    if (!error) {
      toast({ title: "Success", description: "Redeem code deleted" });
      fetchRedeemCodes();
    }
  };

  const handleSendMeetingCredentials = async () => {
    if (!selectedOrder) return;
    if (!meetingData.meeting_id && !meetingData.meeting_link) {
      toast({ title: "Error", description: "Please provide at least meeting ID or meeting link", variant: "destructive" });
      return;
    }
    
    try {
      const { error } = await supabase.from('meeting_credentials').upsert({
        student_id: selectedOrder.student_id,
        course_id: selectedOrder.course_id,
        meeting_type: meetingData.meeting_type,
        meeting_link: meetingData.meeting_link || null,
        meeting_id: meetingData.meeting_id || null,
        meeting_password: meetingData.meeting_password || null,
        class_timings: meetingData.class_timings || null,
        additional_notes: meetingData.additional_notes || null,
        sent_at: new Date().toISOString()
      }, { onConflict: 'student_id,course_id' });
      
      if (error) throw error;
      
      toast({ title: "Success", description: "Meeting credentials sent to student" });
      setMeetingDialogOpen(false);
      setSelectedOrder(null);
      setMeetingData({
        meeting_type: "zoom",
        meeting_link: "",
        meeting_id: "",
        meeting_password: "",
        class_timings: "",
        additional_notes: ""
      });
    } catch (e: any) {
      toast({ title: "Error", description: e.message, variant: "destructive" });
    }
  };

  const openMeetingDialog = async (order: CourseOrder) => {
    setSelectedOrder(order);
    // Check if credentials already exist
    const { data } = await supabase
      .from('meeting_credentials')
      .select('*')
      .eq('student_id', order.student_id)
      .eq('course_id', order.course_id)
      .single();
    
    if (data) {
      setMeetingData({
        meeting_type: data.meeting_type || "zoom",
        meeting_link: data.meeting_link || "",
        meeting_id: data.meeting_id || "",
        meeting_password: data.meeting_password || "",
        class_timings: data.class_timings || "",
        additional_notes: data.additional_notes || ""
      });
    } else {
      setMeetingData({
        meeting_type: "zoom",
        meeting_link: "",
        meeting_id: "",
        meeting_password: "",
        class_timings: "",
        additional_notes: ""
      });
    }
    setMeetingDialogOpen(true);
  };

  const getStatusBadge = (status: string) => {
    const styles: Record<string, string> = { pending: "bg-amber-500/10 text-amber-600", reviewed: "bg-blue-500/10 text-blue-600", resolved: "bg-green-500/10 text-green-600" };
    return <Badge className={styles[status] || ""}>{status}</Badge>;
  };

  const stats = { total: complaints.length, pending: complaints.filter(c => c.status === 'pending').length, reviewed: complaints.filter(c => c.status === 'reviewed').length, resolved: complaints.filter(c => c.status === 'resolved').length };

  if (loading) return <div className="min-h-screen flex items-center justify-center"><div className="w-16 h-16 border-4 border-primary border-t-transparent rounded-full animate-spin" /></div>;

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-cyber-light/10 to-background">
      <header className="border-b bg-card/50 backdrop-blur-sm sticky top-0 z-50">
        <div className="container mx-auto px-4 py-4 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <img src={logo} alt="Logo" className="w-12 h-12" />
            <h1 className="text-2xl font-bold bg-gradient-to-r from-primary to-secondary bg-clip-text text-transparent">Admin Dashboard</h1>
          </div>
          <div className="flex gap-2">
            {/* Settings Dialog */}
            <Dialog open={settingsOpen} onOpenChange={setSettingsOpen}>
              <DialogTrigger asChild><Button variant="outline"><Settings className="w-4 h-4 mr-2" />Settings</Button></DialogTrigger>
              <DialogContent className="max-w-lg max-h-[85vh] overflow-y-auto">
                <DialogHeader><DialogTitle>Admin Settings</DialogTitle></DialogHeader>
                <div className="space-y-4 mt-4">
                  <p className="text-sm text-muted-foreground">Logged in as: <span className="font-mono font-bold">{user?.email}</span></p>
                  <div className="space-y-3">
                    <div><Label>New Password</Label><Input type="password" value={passwordData.newPassword} onChange={e => setPasswordData({...passwordData, newPassword: e.target.value})} /></div>
                    <div><Label>Confirm Password</Label><Input type="password" value={passwordData.confirmPassword} onChange={e => setPasswordData({...passwordData, confirmPassword: e.target.value})} /></div>
                    <Button onClick={handleChangePassword} className="w-full"><Key className="w-4 h-4 mr-2" />Change Password</Button>
                  </div>
                  <div className="mt-4 p-4 bg-muted rounded space-y-3">
                    <p className="text-xs text-muted-foreground">Total Registered Students: <span className="font-bold text-foreground">{students.length}</span></p>
                    <div className="border-t pt-3">
                      <p className="text-xs text-muted-foreground mb-2">To register a new admin, use the registration page with the secret key configured in your backend secrets.</p>
                      <Button 
                        className="w-full mt-3" 
                        variant="outline" 
                        onClick={() => { setSettingsOpen(false); navigate('/admin/register'); }}
                      >
                        <Shield className="w-4 h-4 mr-2" />
                        Register New Admin
                      </Button>
                    </div>
                  </div>
                </div>
              </DialogContent>
            </Dialog>
            <Button onClick={handleLogout} variant="outline"><LogOut className="w-4 h-4 mr-2" />Logout</Button>
          </div>
        </div>
      </header>

      <main className="container mx-auto px-4 py-8 space-y-6">
        <Tabs value={mainTab} onValueChange={setMainTab}>
          <TabsList>
            <TabsTrigger value="complaints"><FileText className="w-4 h-4 mr-2" />Complaints</TabsTrigger>
            <TabsTrigger value="courses"><BookOpen className="w-4 h-4 mr-2" />Courses</TabsTrigger>
            <TabsTrigger value="orders"><ShoppingCart className="w-4 h-4 mr-2" />Orders</TabsTrigger>
            <TabsTrigger value="students"><Users className="w-4 h-4 mr-2" />Students</TabsTrigger>
            <TabsTrigger value="redeem"><Gift className="w-4 h-4 mr-2" />Redeem Codes</TabsTrigger>
          </TabsList>

          {/* Complaints Tab */}
          <TabsContent value="complaints" className="space-y-6 mt-6">
            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <Card><CardHeader className="pb-2"><CardTitle className="text-sm text-muted-foreground">Total</CardTitle></CardHeader><CardContent><p className="text-3xl font-bold">{stats.total}</p></CardContent></Card>
              <Card className="border-amber-500/20"><CardHeader className="pb-2"><CardTitle className="text-sm text-amber-500">Pending</CardTitle></CardHeader><CardContent><p className="text-3xl font-bold text-amber-500">{stats.pending}</p></CardContent></Card>
              <Card className="border-blue-500/20"><CardHeader className="pb-2"><CardTitle className="text-sm text-blue-500">Reviewing</CardTitle></CardHeader><CardContent><p className="text-3xl font-bold text-blue-500">{stats.reviewed}</p></CardContent></Card>
              <Card className="border-green-500/20"><CardHeader className="pb-2"><CardTitle className="text-sm text-green-500">Resolved</CardTitle></CardHeader><CardContent><p className="text-3xl font-bold text-green-500">{stats.resolved}</p></CardContent></Card>
            </div>
            <Card>
              <CardHeader><div className="flex gap-4"><Input placeholder="Search..." value={searchTerm} onChange={e => setSearchTerm(e.target.value)} className="max-w-xs" /><Select value={statusFilter} onValueChange={setStatusFilter}><SelectTrigger className="w-40"><SelectValue /></SelectTrigger><SelectContent><SelectItem value="all">All</SelectItem><SelectItem value="pending">Pending</SelectItem><SelectItem value="reviewed">Reviewing</SelectItem><SelectItem value="resolved">Resolved</SelectItem></SelectContent></Select></div></CardHeader>
              <CardContent>
                <Table><TableHeader><TableRow><TableHead>Tracking #</TableHead><TableHead>Name</TableHead><TableHead>Type</TableHead><TableHead>Status</TableHead><TableHead>Date</TableHead><TableHead>Actions</TableHead></TableRow></TableHeader>
                  <TableBody>{filteredComplaints.map(c => (
                    <TableRow key={c.id} className="cursor-pointer hover:bg-muted/50" onClick={() => { setSelectedComplaint(c); setViewDialogOpen(true); }}>
                      <TableCell className="font-mono text-xs">{c.tracking_number}</TableCell>
                      <TableCell>{c.name}</TableCell>
                      <TableCell><Badge variant="outline">{c.complaint_type.replace("_", " ")}</Badge></TableCell>
                      <TableCell>{getStatusBadge(c.status)}</TableCell>
                      <TableCell>{new Date(c.created_at).toLocaleDateString()}</TableCell>
                      <TableCell>
                        <div className="flex gap-1" onClick={e => e.stopPropagation()}>
                          <Button variant="ghost" size="sm" onClick={() => { setSelectedComplaint(c); setViewDialogOpen(true); }}><Eye className="w-4 h-4" /></Button>
                          <Button variant="ghost" size="sm" onClick={() => { setSelectedComplaint(c); setNewStatus(c.status as any); setAdminNotes(c.admin_notes || ""); setEditDialogOpen(true); }}><Edit className="w-4 h-4" /></Button>
                          <Button variant="ghost" size="sm" className="text-destructive hover:text-destructive" onClick={() => handleDeleteComplaint(c.id)}><Trash2 className="w-4 h-4" /></Button>
                        </div>
                      </TableCell>
                    </TableRow>
                  ))}</TableBody>
                </Table>
              </CardContent>
            </Card>
          </TabsContent>

          {/* Courses Tab */}
          <TabsContent value="courses" className="mt-6">
            <Card>
              <CardHeader className="flex flex-row items-center justify-between">
                <div><CardTitle>Course Management</CardTitle><CardDescription>Add online/offline courses</CardDescription></div>
                <Dialog open={courseDialogOpen} onOpenChange={o => { setCourseDialogOpen(o); if (!o) { setEditingCourse(null); setCourseData({ title: "", description: "", price: "", course_type: "online", thumbnail_url: "" }); } }}>
                  <DialogTrigger asChild><Button><Plus className="w-4 h-4 mr-2" />Add Course</Button></DialogTrigger>
                  <DialogContent>
                    <DialogHeader><DialogTitle>{editingCourse ? "Edit" : "Add"} Course</DialogTitle></DialogHeader>
                    <div className="space-y-4 mt-4">
                      <div><Label>Title</Label><Input value={courseData.title} onChange={e => setCourseData({...courseData, title: e.target.value})} /></div>
                      <div><Label>Description</Label><Textarea value={courseData.description} onChange={e => setCourseData({...courseData, description: e.target.value})} /></div>
                      <div className="grid grid-cols-2 gap-4">
                        <div><Label>Price (₹)</Label><Input type="number" value={courseData.price} onChange={e => setCourseData({...courseData, price: e.target.value})} /></div>
                        <div><Label>Type</Label><Select value={courseData.course_type} onValueChange={v => setCourseData({...courseData, course_type: v})}><SelectTrigger><SelectValue /></SelectTrigger><SelectContent><SelectItem value="online"><Monitor className="w-4 h-4 inline mr-2" />Online</SelectItem><SelectItem value="offline"><Building className="w-4 h-4 inline mr-2" />Offline</SelectItem></SelectContent></Select></div>
                      </div>
                      <div><Label>Thumbnail URL</Label><Input value={courseData.thumbnail_url} onChange={e => setCourseData({...courseData, thumbnail_url: e.target.value})} placeholder="https://..." /></div>
                    </div>
                    <DialogFooter className="mt-4"><Button variant="outline" onClick={() => setCourseDialogOpen(false)}>Cancel</Button><Button onClick={handleSaveCourse}>{editingCourse ? "Update" : "Create"}</Button></DialogFooter>
                  </DialogContent>
                </Dialog>
              </CardHeader>
              <CardContent>
                <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
                  {courses.map(c => (
                    <Card key={c.id} className="overflow-hidden">
                      {c.thumbnail_url && <img src={c.thumbnail_url} alt={c.title} className="aspect-video object-cover" onError={e => (e.target as HTMLImageElement).src = "/placeholder.svg"} />}
                      <CardContent className="p-4">
                        <div className="flex justify-between"><h3 className="font-semibold">{c.title}</h3><Badge>{c.course_type === "online" ? <><Monitor className="w-3 h-3 mr-1" />Online</> : <><Building className="w-3 h-3 mr-1" />Offline</>}</Badge></div>
                        <p className="text-sm text-muted-foreground mt-1 line-clamp-2">{c.description || "No description"}</p>
                        <div className="flex justify-between items-center mt-4">
                          <span className="text-lg font-bold text-primary">₹{c.price}</span>
                          <div className="flex gap-2">
                            <Button variant="outline" size="sm" onClick={() => { setEditingCourse(c); setCourseData({ title: c.title, description: c.description || "", price: c.price.toString(), course_type: c.course_type, thumbnail_url: c.thumbnail_url || "" }); setCourseDialogOpen(true); }}><Edit className="w-4 h-4" /></Button>
                            <Button variant="destructive" size="sm" onClick={() => handleDeleteCourse(c.id)}><Trash2 className="w-4 h-4" /></Button>
                          </div>
                        </div>
                      </CardContent>
                    </Card>
                  ))}
                  {courses.length === 0 && <div className="col-span-full text-center py-12 text-muted-foreground"><BookOpen className="w-12 h-12 mx-auto mb-4 opacity-50" /><p>No courses yet</p></div>}
                </div>
              </CardContent>
            </Card>
          </TabsContent>

          {/* Orders Tab */}
          <TabsContent value="orders" className="mt-6">
            <Card>
              <CardHeader><CardTitle>Course Orders</CardTitle><CardDescription>Manage student course orders</CardDescription></CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Order ID</TableHead>
                      <TableHead>Student</TableHead>
                      <TableHead>Course</TableHead>
                      <TableHead>Amount</TableHead>
                      <TableHead>Order Status</TableHead>
                      <TableHead>Payment</TableHead>
                      <TableHead>Date</TableHead>
                      <TableHead>Actions</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {orders.map(o => (
                      <TableRow key={o.id}>
                        <TableCell className="font-mono text-xs">{o.id.slice(0, 8)}</TableCell>
                        <TableCell>
                          <div>
                            <p className="font-medium">{o.students?.first_name} {o.students?.last_name}</p>
                            <p className="text-xs text-muted-foreground">{o.students?.email}</p>
                          </div>
                        </TableCell>
                        <TableCell>
                          <Badge variant="outline">
                            {o.courses?.course_type === "online" ? <Monitor className="w-3 h-3 mr-1" /> : <Building className="w-3 h-3 mr-1" />}
                            {o.courses?.title}
                          </Badge>
                        </TableCell>
                        <TableCell className="font-bold">₹{o.amount}</TableCell>
                        <TableCell>
                          {o.order_status === 'cancellation_requested' ? (
                            <div className="flex items-center gap-1">
                              <Badge className="bg-orange-500/10 text-orange-600">Cancel Request</Badge>
                              <Button 
                                variant="ghost" 
                                size="sm" 
                                className="text-green-600 hover:text-green-700 h-7 w-7 p-0"
                                onClick={() => handleUpdateOrder(o.id, 'cancelled', o.payment_status)}
                                title="Approve Cancellation"
                              >
                                <CheckCircle className="w-4 h-4" />
                              </Button>
                              <Button 
                                variant="ghost" 
                                size="sm" 
                                className="text-red-600 hover:text-red-700 h-7 w-7 p-0"
                                onClick={() => handleUpdateOrder(o.id, 'confirmed', o.payment_status)}
                                title="Reject Cancellation"
                              >
                                <XCircle className="w-4 h-4" />
                              </Button>
                            </div>
                          ) : (
                            <Select value={o.order_status} onValueChange={v => handleUpdateOrder(o.id, v, o.payment_status)}>
                              <SelectTrigger className="w-28"><SelectValue /></SelectTrigger>
                              <SelectContent>
                                <SelectItem value="pending">Pending</SelectItem>
                                <SelectItem value="confirmed">Confirmed</SelectItem>
                                <SelectItem value="cancelled">Cancelled</SelectItem>
                              </SelectContent>
                            </Select>
                          )}
                        </TableCell>
                        <TableCell>
                          <Select value={o.payment_status} onValueChange={v => handleUpdateOrder(o.id, o.order_status, v)}>
                            <SelectTrigger className="w-28"><SelectValue /></SelectTrigger>
                            <SelectContent>
                              <SelectItem value="pending">Pending</SelectItem>
                              <SelectItem value="paid">Paid</SelectItem>
                              <SelectItem value="refunded">Refunded</SelectItem>
                            </SelectContent>
                          </Select>
                        </TableCell>
                        <TableCell>{new Date(o.created_at).toLocaleDateString()}</TableCell>
                        <TableCell>
                          <Button 
                            variant="outline" 
                            size="sm" 
                            onClick={() => openMeetingDialog(o)}
                            title="Send Meeting Credentials"
                          >
                            <Send className="w-4 h-4 mr-1" />
                            Credentials
                          </Button>
                        </TableCell>
                      </TableRow>
                    ))}
                    {orders.length === 0 && (
                      <TableRow><TableCell colSpan={7} className="text-center py-8 text-muted-foreground">No orders yet</TableCell></TableRow>
                    )}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          </TabsContent>

          {/* Students Tab */}
          <TabsContent value="students" className="mt-6">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2"><Users className="w-5 h-5" />Student Management</CardTitle>
                <CardDescription>Manage registered students - block, reject, or delete</CardDescription>
              </CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Name</TableHead>
                      <TableHead>Email</TableHead>
                      <TableHead>Phone</TableHead>
                      <TableHead>Location</TableHead>
                      <TableHead>Status</TableHead>
                      <TableHead>Registered</TableHead>
                      <TableHead>Actions</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {students.map(s => (
                      <TableRow key={s.id}>
                        <TableCell>
                          <div className="font-medium">{s.first_name} {s.last_name}</div>
                          <div className="text-xs text-muted-foreground capitalize">{s.gender}</div>
                        </TableCell>
                        <TableCell>{s.email}</TableCell>
                        <TableCell>{s.country_code || "+91"} {s.phone}</TableCell>
                        <TableCell>{s.state}, {s.country}</TableCell>
                        <TableCell>
                          <div className="flex flex-col gap-1">
                            {s.is_blocked && <Badge variant="destructive" className="text-xs"><Ban className="w-3 h-3 mr-1" />Blocked</Badge>}
                            {s.is_rejected && <Badge variant="outline" className="text-xs border-orange-500 text-orange-500"><XCircle className="w-3 h-3 mr-1" />Rejected</Badge>}
                            {!s.is_blocked && !s.is_rejected && <Badge variant="outline" className="text-xs border-green-500 text-green-500"><CheckCircle className="w-3 h-3 mr-1" />Active</Badge>}
                          </div>
                        </TableCell>
                        <TableCell>{new Date(s.created_at).toLocaleDateString()}</TableCell>
                        <TableCell>
                          <div className="flex gap-1">
                            <Button 
                              variant="ghost" 
                              size="sm" 
                              className={s.is_blocked ? "text-green-600" : "text-orange-600"}
                              onClick={() => handleBlockStudent(s.id, !s.is_blocked)}
                              title={s.is_blocked ? "Unblock Student" : "Block Student"}
                            >
                              <Ban className="w-4 h-4" />
                            </Button>
                            <Button 
                              variant="ghost" 
                              size="sm"
                              className={s.is_rejected ? "text-green-600" : "text-amber-600"}
                              onClick={() => handleRejectStudent(s.id, !s.is_rejected)}
                              title={s.is_rejected ? "Approve Student" : "Reject Student"}
                            >
                              <XCircle className="w-4 h-4" />
                            </Button>
                            <Button 
                              variant="ghost" 
                              size="sm" 
                              className="text-destructive hover:text-destructive"
                              onClick={() => handleDeleteStudent(s.id)}
                              title="Delete Student"
                            >
                              <Trash2 className="w-4 h-4" />
                            </Button>
                          </div>
                        </TableCell>
                      </TableRow>
                    ))}
                    {students.length === 0 && (
                      <TableRow><TableCell colSpan={7} className="text-center py-8 text-muted-foreground">No students registered yet</TableCell></TableRow>
                    )}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          </TabsContent>

          {/* Redeem Codes Tab */}
          <TabsContent value="redeem" className="mt-6">
            <Card>
              <CardHeader className="flex flex-row items-center justify-between">
                <div>
                  <CardTitle className="flex items-center gap-2"><Gift className="w-5 h-5" />Redeem Code Management</CardTitle>
                  <CardDescription>Create and manage discount codes for courses</CardDescription>
                </div>
                <Dialog open={redeemDialogOpen} onOpenChange={setRedeemDialogOpen}>
                  <DialogTrigger asChild>
                    <Button><Plus className="w-4 h-4 mr-2" />Add Code</Button>
                  </DialogTrigger>
                  <DialogContent>
                    <DialogHeader>
                      <DialogTitle>Create Redeem Code</DialogTitle>
                      <DialogDescription>Add a new discount code</DialogDescription>
                    </DialogHeader>
                    <div className="space-y-4 mt-4">
                      <div>
                        <Label>Code</Label>
                        <Input 
                          value={redeemData.code} 
                          onChange={e => setRedeemData({...redeemData, code: e.target.value.toUpperCase()})} 
                          placeholder="e.g. SAVE100"
                        />
                      </div>
                      <div>
                        <Label>Discount Amount (₹)</Label>
                        <Input 
                          type="number" 
                          value={redeemData.amount} 
                          onChange={e => setRedeemData({...redeemData, amount: e.target.value})} 
                          placeholder="100"
                        />
                      </div>
                    </div>
                    <DialogFooter className="mt-4">
                      <Button variant="outline" onClick={() => setRedeemDialogOpen(false)}>Cancel</Button>
                      <Button onClick={handleAddRedeemCode}><Plus className="w-4 h-4 mr-2" />Create Code</Button>
                    </DialogFooter>
                  </DialogContent>
                </Dialog>
              </CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Code</TableHead>
                      <TableHead>Amount</TableHead>
                      <TableHead>Status</TableHead>
                      <TableHead>Used By</TableHead>
                      <TableHead>Created</TableHead>
                      <TableHead>Actions</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {redeemCodes.map(code => (
                      <TableRow key={code.id}>
                        <TableCell className="font-mono font-bold text-lg">{code.code}</TableCell>
                        <TableCell className="font-bold text-green-600">₹{code.amount}</TableCell>
                        <TableCell>
                          {code.is_used ? (
                            <Badge variant="outline" className="border-gray-400 text-gray-500">Used</Badge>
                          ) : (
                            <Badge className="bg-green-500/10 text-green-600">Available</Badge>
                          )}
                        </TableCell>
                        <TableCell>
                          {code.used_at ? (
                            <span className="text-sm text-muted-foreground">
                              {new Date(code.used_at).toLocaleDateString()}
                            </span>
                          ) : (
                            <span className="text-muted-foreground">-</span>
                          )}
                        </TableCell>
                        <TableCell>{new Date(code.created_at).toLocaleDateString()}</TableCell>
                        <TableCell>
                          <Button 
                            variant="ghost" 
                            size="sm" 
                            className="text-destructive hover:text-destructive"
                            onClick={() => handleDeleteRedeemCode(code.id)}
                          >
                            <Trash2 className="w-4 h-4" />
                          </Button>
                        </TableCell>
                      </TableRow>
                    ))}
                    {redeemCodes.length === 0 && (
                      <TableRow>
                        <TableCell colSpan={6} className="text-center py-8 text-muted-foreground">
                          <Gift className="w-12 h-12 mx-auto mb-4 opacity-50" />
                          <p>No redeem codes yet</p>
                        </TableCell>
                      </TableRow>
                    )}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          </TabsContent>
        </Tabs>
      </main>

      {/* View Complaint Dialog */}
      <Dialog open={viewDialogOpen} onOpenChange={setViewDialogOpen}>
        <DialogContent className="max-w-3xl max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle className="text-xl">Complaint Details</DialogTitle>
            <DialogDescription>Tracking: {selectedComplaint?.tracking_number}</DialogDescription>
          </DialogHeader>
          {selectedComplaint && (
            <div className="space-y-6">
              <div className="grid grid-cols-2 md:grid-cols-3 gap-4">
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Name</Label><p className="font-medium flex items-center gap-2"><User className="w-4 h-4" />{selectedComplaint.name}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Phone</Label><p className="font-medium flex items-center gap-2"><Phone className="w-4 h-4" />{selectedComplaint.country_code || "+91"} {selectedComplaint.phone}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Gender</Label><p className="font-medium capitalize">{selectedComplaint.gender}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Date of Birth</Label><p className="font-medium flex items-center gap-2"><Calendar className="w-4 h-4" />{new Date(selectedComplaint.date_of_birth).toLocaleDateString()}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Location</Label><p className="font-medium flex items-center gap-2"><MapPin className="w-4 h-4" />{selectedComplaint.state}, {selectedComplaint.country}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Status</Label><p>{getStatusBadge(selectedComplaint.status)}</p></div>
                <div className="space-y-1"><Label className="text-muted-foreground text-xs">Complaint Type</Label><p className="font-medium">{selectedComplaint.complaint_type.replace("_", " ")}</p></div>
                {selectedComplaint.incident_date && <div className="space-y-1"><Label className="text-muted-foreground text-xs">Incident Date</Label><p className="font-medium flex items-center gap-2"><Calendar className="w-4 h-4" />{selectedComplaint.incident_date}</p></div>}
                {selectedComplaint.incident_time && <div className="space-y-1"><Label className="text-muted-foreground text-xs">Incident Time</Label><p className="font-medium flex items-center gap-2"><Clock className="w-4 h-4" />{selectedComplaint.incident_time}</p></div>}
              </div>
              
              {selectedComplaint.comment && (
                <div className="space-y-2">
                  <Label className="text-muted-foreground text-xs flex items-center gap-2"><MessageSquare className="w-4 h-4" />Comments</Label>
                  <div className="bg-muted p-4 rounded-lg whitespace-pre-wrap">{selectedComplaint.comment}</div>
                </div>
              )}

              {selectedComplaint.admin_notes && (
                <div className="space-y-2">
                  <Label className="text-muted-foreground text-xs">Admin Notes</Label>
                  <div className="bg-blue-50 dark:bg-blue-950 p-4 rounded-lg border border-blue-200 dark:border-blue-800">{selectedComplaint.admin_notes}</div>
                </div>
              )}

              {/* Evidence Section */}
              {(selectedComplaint.image_url || selectedComplaint.video_url) && (
                <div className="space-y-4">
                  <Label className="text-muted-foreground text-xs font-semibold">Uploaded Evidence</Label>
                  <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                    {selectedComplaint.image_url && (
                      <div className="space-y-2">
                        <Label className="flex items-center gap-2"><Image className="w-4 h-4" />Image Evidence</Label>
                        <a href={selectedComplaint.image_url} target="_blank" rel="noopener noreferrer">
                          <img src={selectedComplaint.image_url} alt="Evidence" className="w-full h-48 object-cover rounded-lg border hover:opacity-90 transition cursor-pointer" onError={e => (e.target as HTMLImageElement).src = "/placeholder.svg"} />
                        </a>
                        <Button variant="outline" size="sm" className="w-full" onClick={() => window.open(selectedComplaint.image_url!, '_blank')}>
                          <Eye className="w-4 h-4 mr-2" />View Full Image
                        </Button>
                      </div>
                    )}
                    {selectedComplaint.video_url && (
                      <div className="space-y-2">
                        <Label className="flex items-center gap-2"><Video className="w-4 h-4" />Video Evidence</Label>
                        <video src={selectedComplaint.video_url} controls className="w-full h-48 object-cover rounded-lg border" />
                        <Button variant="outline" size="sm" className="w-full" onClick={() => window.open(selectedComplaint.video_url!, '_blank')}>
                          <Eye className="w-4 h-4 mr-2" />View Full Video
                        </Button>
                      </div>
                    )}
                  </div>
                </div>
              )}

              <DialogFooter>
                <Button variant="outline" onClick={() => setViewDialogOpen(false)}>Close</Button>
                <Button onClick={() => { setViewDialogOpen(false); setNewStatus(selectedComplaint.status as any); setAdminNotes(selectedComplaint.admin_notes || ""); setEditDialogOpen(true); }}>
                  <Edit className="w-4 h-4 mr-2" />Update Status
                </Button>
              </DialogFooter>
            </div>
          )}
        </DialogContent>
      </Dialog>

      {/* Edit Status Dialog */}
      <Dialog open={editDialogOpen} onOpenChange={setEditDialogOpen}>
        <DialogContent>
          <DialogHeader><DialogTitle>Update Complaint Status</DialogTitle></DialogHeader>
          <div className="space-y-4">
            <div>
              <Label>Status</Label>
              <Select value={newStatus} onValueChange={v => setNewStatus(v as any)}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  <SelectItem value="pending"><AlertCircle className="w-4 h-4 inline mr-2 text-amber-500" />Pending</SelectItem>
                  <SelectItem value="reviewed"><RefreshCw className="w-4 h-4 inline mr-2 text-blue-500" />Reviewing</SelectItem>
                  <SelectItem value="resolved"><CheckCircle className="w-4 h-4 inline mr-2 text-green-500" />Resolved</SelectItem>
                </SelectContent>
              </Select>
            </div>
            <div>
              <Label>Admin Notes</Label>
              <Textarea value={adminNotes} onChange={e => setAdminNotes(e.target.value)} placeholder="Add notes about this complaint..." />
            </div>
          </div>
          <DialogFooter className="mt-4">
            <Button variant="outline" onClick={() => setEditDialogOpen(false)}>Cancel</Button>
            <Button onClick={handleUpdateComplaint}>Update Status</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Meeting Credentials Dialog */}
      <Dialog open={meetingDialogOpen} onOpenChange={(open) => { setMeetingDialogOpen(open); if (!open) setSelectedOrder(null); }}>
        <DialogContent className="max-w-lg">
          <DialogHeader>
            <DialogTitle className="flex items-center gap-2">
              <Send className="w-5 h-5" />
              Send Meeting Credentials
            </DialogTitle>
            <DialogDescription>
              Send Zoom or Google Meet credentials to {selectedOrder?.students?.first_name} {selectedOrder?.students?.last_name} for {selectedOrder?.courses?.title}
            </DialogDescription>
          </DialogHeader>
          <div className="space-y-4 mt-4">
            <div>
              <Label>Meeting Type</Label>
              <Select value={meetingData.meeting_type} onValueChange={v => setMeetingData({...meetingData, meeting_type: v})}>
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="zoom">
                    <div className="flex items-center gap-2">
                      <Video className="w-4 h-4 text-blue-500" />
                      Zoom Meeting
                    </div>
                  </SelectItem>
                  <SelectItem value="google_meet">
                    <div className="flex items-center gap-2">
                      <Video className="w-4 h-4 text-green-500" />
                      Google Meet
                    </div>
                  </SelectItem>
                </SelectContent>
              </Select>
            </div>
            
            <div>
              <Label className="flex items-center gap-2">
                <LinkIcon className="w-4 h-4" />
                Meeting Link
              </Label>
              <Input 
                value={meetingData.meeting_link} 
                onChange={e => setMeetingData({...meetingData, meeting_link: e.target.value})} 
                placeholder={meetingData.meeting_type === "zoom" ? "https://zoom.us/j/..." : "https://meet.google.com/..."}
              />
            </div>
            
            <div className="grid grid-cols-2 gap-4">
              <div>
                <Label>Meeting ID</Label>
                <Input 
                  value={meetingData.meeting_id} 
                  onChange={e => setMeetingData({...meetingData, meeting_id: e.target.value})} 
                  placeholder="123 456 7890"
                />
              </div>
              <div>
                <Label>Meeting Password</Label>
                <Input 
                  value={meetingData.meeting_password} 
                  onChange={e => setMeetingData({...meetingData, meeting_password: e.target.value})} 
                  placeholder="abc123"
                />
              </div>
            </div>
            
            <div>
              <Label className="flex items-center gap-2">
                <Clock className="w-4 h-4" />
                Class Timings
              </Label>
              <Input 
                value={meetingData.class_timings} 
                onChange={e => setMeetingData({...meetingData, class_timings: e.target.value})} 
                placeholder="e.g., Mon-Fri 10:00 AM - 11:00 AM IST"
              />
            </div>
            
            <div>
              <Label>Additional Notes</Label>
              <Textarea 
                value={meetingData.additional_notes} 
                onChange={e => setMeetingData({...meetingData, additional_notes: e.target.value})} 
                placeholder="Any additional instructions for the student..."
                rows={3}
              />
            </div>
          </div>
          <DialogFooter className="mt-4">
            <Button variant="outline" onClick={() => setMeetingDialogOpen(false)}>Cancel</Button>
            <Button onClick={handleSendMeetingCredentials}>
              <Send className="w-4 h-4 mr-2" />
              Send Credentials
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
};

export default AdminDashboard;
