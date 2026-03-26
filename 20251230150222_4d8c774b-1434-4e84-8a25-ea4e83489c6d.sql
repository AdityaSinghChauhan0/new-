import { useEffect, useState } from "react";
import { useNavigate, Link } from "react-router-dom";
import { User, ShoppingCart, LogOut, Video, Clock, Key, Link as LinkIcon, FileText, Calendar, ArrowLeft, XCircle } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Badge } from "@/components/ui/badge";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import { AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent, AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle } from "@/components/ui/alert-dialog";
import logo from "@/assets/logo.png";
import type { User as SupabaseUser, Session } from "@supabase/supabase-js";

interface Student {
  id: string;
  first_name: string;
  last_name: string;
  email: string;
  phone: string;
  country_code?: string;
  gender: string;
  date_of_birth: string;
  country: string;
  state: string;
}

interface Order {
  id: string;
  course_id: string;
  amount: number;
  order_status: string;
  payment_status: string;
  created_at: string;
  courses?: { title: string; course_type: string };
}

interface MeetingCredential {
  id: string;
  course_id: string;
  meeting_type: string;
  meeting_link: string | null;
  meeting_id: string | null;
  meeting_password: string | null;
  class_timings: string | null;
  additional_notes: string | null;
  sent_at: string | null;
  courses?: { title: string };
}

const StudentProfile = () => {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [user, setUser] = useState<SupabaseUser | null>(null);
  const [session, setSession] = useState<Session | null>(null);
  const [student, setStudent] = useState<Student | null>(null);
  const [orders, setOrders] = useState<Order[]>([]);
  const [credentials, setCredentials] = useState<MeetingCredential[]>([]);
  const [loading, setLoading] = useState(true);
  const [cancelDialogOpen, setCancelDialogOpen] = useState(false);
  const [orderToCancel, setOrderToCancel] = useState<Order | null>(null);

  useEffect(() => {
    // Set up auth state listener
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (event, session) => {
        setSession(session);
        setUser(session?.user ?? null);
        
        if (!session) {
          navigate('/student/login');
        }
      }
    );

    // Check for existing session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      setUser(session?.user ?? null);
      
      if (!session) {
        navigate('/student/login');
      } else {
        fetchStudentData(session.user.id);
      }
    });

    return () => subscription.unsubscribe();
  }, [navigate]);

  const fetchStudentData = async (userId: string) => {
    // Fetch student profile by user_id
    const { data: studentData, error: studentError } = await supabase
      .from('students')
      .select('*')
      .eq('user_id', userId)
      .maybeSingle();
    
    if (studentError || !studentData) {
      toast({ 
        title: "Error", 
        description: "Student profile not found", 
        variant: "destructive" 
      });
      await supabase.auth.signOut();
      navigate('/student/login');
      return;
    }
    
    setStudent(studentData as Student);

    // Fetch orders with course info
    const { data: ordersData } = await supabase
      .from('course_orders')
      .select('*, courses(title, course_type)')
      .eq('student_id', studentData.id)
      .order('created_at', { ascending: false });
    
    if (ordersData) setOrders(ordersData as unknown as Order[]);

    // Fetch meeting credentials
    const { data: credentialsData } = await supabase
      .from('meeting_credentials')
      .select('*')
      .eq('student_id', studentData.id)
      .order('sent_at', { ascending: false });
    
    if (credentialsData && credentialsData.length > 0) {
      // Fetch course titles separately since there's no FK relationship
      const courseIds = [...new Set(credentialsData.map(c => c.course_id))];
      const { data: coursesData } = await supabase
        .from('courses')
        .select('id, title')
        .in('id', courseIds);
      
      const coursesMap = new Map(coursesData?.map(c => [c.id, c.title]) || []);
      const credentialsWithCourses = credentialsData.map(cred => ({
        ...cred,
        courses: { title: coursesMap.get(cred.course_id) || 'Unknown Course' }
      }));
      setCredentials(credentialsWithCourses as unknown as MeetingCredential[]);
    }
    
    setLoading(false);
  };

  const handleLogout = async () => {
    await supabase.auth.signOut();
    toast({ title: "Logged out", description: "You have been logged out successfully" });
    navigate('/student/login');
  };

  const openCancelDialog = (order: Order) => {
    setOrderToCancel(order);
    setCancelDialogOpen(true);
  };

  const confirmCancelOrder = async () => {
    if (!orderToCancel) return;
    
    const { error } = await supabase
      .from('course_orders')
      .update({ order_status: 'cancellation_requested' })
      .eq('id', orderToCancel.id);
    
    if (error) {
      toast({ title: "Error", description: "Failed to request cancellation", variant: "destructive" });
    } else {
      toast({ title: "Cancellation Requested", description: "Your cancellation request has been sent to admin for approval" });
      setOrders(orders.map(o => o.id === orderToCancel.id ? { ...o, order_status: 'cancellation_requested' } : o));
    }
    
    setCancelDialogOpen(false);
    setOrderToCancel(null);
  };

  const getStatusBadge = (status: string, type: 'order' | 'payment') => {
    const orderStyles: Record<string, string> = {
      pending: "bg-amber-500/10 text-amber-600",
      confirmed: "bg-green-500/10 text-green-600",
      cancelled: "bg-red-500/10 text-red-600",
      cancellation_requested: "bg-orange-500/10 text-orange-600"
    };
    const paymentStyles: Record<string, string> = {
      pending: "bg-amber-500/10 text-amber-600",
      paid: "bg-green-500/10 text-green-600",
      refunded: "bg-blue-500/10 text-blue-600"
    };
    const styles = type === 'order' ? orderStyles : paymentStyles;
    return <Badge className={styles[status] || ""}>{status.replace('_', ' ')}</Badge>;
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="w-16 h-16 border-4 border-primary border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-background to-primary/5">
      {/* Header */}
      <header className="border-b bg-card/50 backdrop-blur-sm sticky top-0 z-50">
        <div className="container mx-auto px-4 py-4 flex items-center justify-between">
          <div className="flex items-center gap-4">
            <Link to="/">
              <img src={logo} alt="Logo" className="w-12 h-12" />
            </Link>
            <h1 className="text-xl font-bold">Student Profile</h1>
          </div>
          <div className="flex items-center gap-4">
            {student && (
              <Link 
                to="/student/profile" 
                className="flex items-center gap-2 text-primary hover:underline font-medium"
              >
                <User className="w-4 h-4" />
                {student.first_name} {student.last_name}
              </Link>
            )}
            <div className="flex gap-2">
              <Link to="/courses">
                <Button variant="outline">
                  <ArrowLeft className="w-4 h-4 mr-2" />
                  Courses
                </Button>
              </Link>
              <Button onClick={handleLogout} variant="outline">
                <LogOut className="w-4 h-4 mr-2" />
                Logout
              </Button>
            </div>
          </div>
        </div>
      </header>

      <main className="container mx-auto px-4 py-8">
        <Tabs defaultValue="account" className="space-y-6">
          <TabsList className="grid w-full max-w-md grid-cols-3">
            <TabsTrigger value="account">
              <User className="w-4 h-4 mr-2" />
              My Account
            </TabsTrigger>
            <TabsTrigger value="orders">
              <ShoppingCart className="w-4 h-4 mr-2" />
              My Orders
            </TabsTrigger>
            <TabsTrigger value="credentials">
              <Video className="w-4 h-4 mr-2" />
              Class Access
            </TabsTrigger>
          </TabsList>

          {/* My Account Tab */}
          <TabsContent value="account">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  <User className="w-5 h-5" />
                  Account Information
                </CardTitle>
                <CardDescription>Your personal details</CardDescription>
              </CardHeader>
              <CardContent>
                {student && (
                  <div className="grid gap-4 md:grid-cols-2">
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Full Name</p>
                      <p className="font-medium">{student.first_name} {student.last_name}</p>
                    </div>
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Email</p>
                      <p className="font-medium">{student.email}</p>
                    </div>
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Phone</p>
                      <p className="font-medium">{student.country_code || '+91'} {student.phone}</p>
                    </div>
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Gender</p>
                      <p className="font-medium capitalize">{student.gender}</p>
                    </div>
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Date of Birth</p>
                      <p className="font-medium">{new Date(student.date_of_birth).toLocaleDateString()}</p>
                    </div>
                    <div className="space-y-1">
                      <p className="text-sm text-muted-foreground">Location</p>
                      <p className="font-medium">{student.state}, {student.country}</p>
                    </div>
                  </div>
                )}
              </CardContent>
            </Card>
          </TabsContent>

          {/* My Orders Tab */}
          <TabsContent value="orders">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  <ShoppingCart className="w-5 h-5" />
                  Order History
                </CardTitle>
                <CardDescription>Your course enrollments and orders</CardDescription>
              </CardHeader>
              <CardContent>
                {orders.length === 0 ? (
                  <div className="text-center py-12 text-muted-foreground">
                    <ShoppingCart className="w-12 h-12 mx-auto mb-4 opacity-50" />
                    <p>No orders yet</p>
                    <Link to="/courses">
                      <Button className="mt-4">Browse Courses</Button>
                    </Link>
                  </div>
                ) : (
                  <Table>
                    <TableHeader>
                      <TableRow>
                        <TableHead>Course</TableHead>
                        <TableHead>Amount</TableHead>
                        <TableHead>Order Status</TableHead>
                        <TableHead>Payment</TableHead>
                        <TableHead>Date</TableHead>
                        <TableHead>Action</TableHead>
                      </TableRow>
                    </TableHeader>
                    <TableBody>
                      {orders.map(order => (
                        <TableRow key={order.id}>
                          <TableCell className="font-medium">{order.courses?.title}</TableCell>
                          <TableCell className="font-bold">₹{order.amount}</TableCell>
                          <TableCell>{getStatusBadge(order.order_status, 'order')}</TableCell>
                          <TableCell>{getStatusBadge(order.payment_status, 'payment')}</TableCell>
                          <TableCell>{new Date(order.created_at).toLocaleDateString()}</TableCell>
                          <TableCell>
                            {order.order_status !== 'cancelled' && order.order_status !== 'cancellation_requested' && (
                              <Button
                                variant="outline"
                                size="sm"
                                onClick={() => openCancelDialog(order)}
                                className="text-destructive hover:text-destructive"
                              >
                                <XCircle className="w-4 h-4 mr-1" />
                                Cancel
                              </Button>
                            )}
                            {order.order_status === 'cancellation_requested' && (
                              <span className="text-xs text-muted-foreground">Awaiting approval</span>
                            )}
                          </TableCell>
                        </TableRow>
                      ))}
                    </TableBody>
                  </Table>
                )}
              </CardContent>
            </Card>
          </TabsContent>

          {/* Class Access Tab */}
          <TabsContent value="credentials">
            <Card>
              <CardHeader>
                <CardTitle className="flex items-center gap-2">
                  <Video className="w-5 h-5" />
                  Class Meeting Credentials
                </CardTitle>
                <CardDescription>Your Zoom/Google Meet access details</CardDescription>
              </CardHeader>
              <CardContent>
                {credentials.length === 0 ? (
                  <div className="text-center py-12 text-muted-foreground">
                    <Video className="w-12 h-12 mx-auto mb-4 opacity-50" />
                    <p>No meeting credentials yet</p>
                    <p className="text-sm mt-2">Credentials will appear here once assigned by admin</p>
                  </div>
                ) : (
                  <div className="space-y-4">
                    {credentials.map(cred => (
                      <Card key={cred.id} className="border-primary/20">
                        <CardHeader className="pb-2">
                          <div className="flex items-center justify-between">
                            <CardTitle className="text-lg">{cred.courses?.title || 'Course'}</CardTitle>
                            <Badge variant="outline" className="uppercase">
                              {cred.meeting_type}
                            </Badge>
                          </div>
                        </CardHeader>
                        <CardContent className="space-y-3">
                          {cred.meeting_link && (
                            <div className="flex items-center gap-2">
                              <LinkIcon className="w-4 h-4 text-muted-foreground" />
                              <a 
                                href={cred.meeting_link} 
                                target="_blank" 
                                rel="noopener noreferrer"
                                className="text-primary hover:underline break-all"
                              >
                                {cred.meeting_link}
                              </a>
                            </div>
                          )}
                          {cred.meeting_id && (
                            <div className="flex items-center gap-2">
                              <FileText className="w-4 h-4 text-muted-foreground" />
                              <span className="text-sm">Meeting ID: <span className="font-mono font-bold">{cred.meeting_id}</span></span>
                            </div>
                          )}
                          {cred.meeting_password && (
                            <div className="flex items-center gap-2">
                              <Key className="w-4 h-4 text-muted-foreground" />
                              <span className="text-sm">Password: <span className="font-mono font-bold">{cred.meeting_password}</span></span>
                            </div>
                          )}
                          {cred.class_timings && (
                            <div className="flex items-center gap-2">
                              <Clock className="w-4 h-4 text-muted-foreground" />
                              <span className="text-sm">Timings: <span className="font-medium">{cred.class_timings}</span></span>
                            </div>
                          )}
                          {cred.additional_notes && (
                            <div className="p-3 bg-muted rounded-lg mt-2">
                              <p className="text-sm text-muted-foreground">{cred.additional_notes}</p>
                            </div>
                          )}
                          {cred.sent_at && (
                            <div className="flex items-center gap-2 text-xs text-muted-foreground pt-2 border-t">
                              <Calendar className="w-3 h-3" />
                              Shared on {new Date(cred.sent_at).toLocaleDateString()}
                            </div>
                          )}
                        </CardContent>
                      </Card>
                    ))}
                  </div>
                )}
              </CardContent>
            </Card>
          </TabsContent>
        </Tabs>
      </main>

      {/* Cancel Order Confirmation Dialog */}
      <AlertDialog open={cancelDialogOpen} onOpenChange={setCancelDialogOpen}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Request Order Cancellation</AlertDialogTitle>
            <AlertDialogDescription>
              Are you sure you want to request cancellation for this order? Your request will be sent to the admin for approval.
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel>Keep Order</AlertDialogCancel>
            <AlertDialogAction onClick={confirmCancelOrder} className="bg-destructive text-destructive-foreground hover:bg-destructive/90">
              Request Cancellation
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </div>
  );
};

export default StudentProfile;
