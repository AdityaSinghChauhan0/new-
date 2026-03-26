import { useEffect, useState } from "react";
import { useNavigate, useParams, Link } from "react-router-dom";
import { ArrowLeft, ShoppingCart, CheckCircle, Monitor, Building, Tag, Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle, CardFooter } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import logo from "@/assets/logo.png";
import type { User as SupabaseUser, Session } from "@supabase/supabase-js";

interface Course {
  id: string;
  title: string;
  description: string | null;
  price: number;
  course_type: string;
  thumbnail_url: string | null;
}

const CourseOrder = () => {
  const navigate = useNavigate();
  const { courseId } = useParams();
  const { toast } = useToast();
  const [course, setCourse] = useState<Course | null>(null);
  const [loading, setLoading] = useState(true);
  const [ordering, setOrdering] = useState(false);
  const [successOpen, setSuccessOpen] = useState(false);
  const [orderId, setOrderId] = useState("");
  const [redeemCode, setRedeemCode] = useState("");
  const [validatingCode, setValidatingCode] = useState(false);
  const [appliedDiscount, setAppliedDiscount] = useState<{ code: string; amount: number } | null>(null);
  const [user, setUser] = useState<SupabaseUser | null>(null);
  const [studentId, setStudentId] = useState<string | null>(null);

  useEffect(() => {
    // Set up auth state listener
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (event, session) => {
        if (!session) {
          navigate(`/student/register?courseId=${courseId}`);
        }
      }
    );

    // Check for existing session
    supabase.auth.getSession().then(({ data: { session } }) => {
      if (!session) {
        navigate(`/student/register?courseId=${courseId}`);
        return;
      }
      
      setUser(session.user);
      fetchStudentAndCourse(session.user.id);
    });

    return () => subscription.unsubscribe();
  }, [courseId, navigate]);

  const fetchStudentAndCourse = async (userId: string) => {
    // Fetch student info
    const { data: student, error: studentError } = await supabase
      .from('students')
      .select('id')
      .eq('user_id', userId)
      .maybeSingle();
    
    if (studentError || !student) {
      toast({ title: "Error", description: "Student profile not found", variant: "destructive" });
      navigate(`/student/register?courseId=${courseId}`);
      return;
    }
    
    setStudentId(student.id);

    // Fetch course info
    const { data, error } = await supabase
      .from('courses')
      .select('*')
      .eq('id', courseId)
      .single();

    if (error || !data) {
      toast({ title: "Error", description: "Course not found", variant: "destructive" });
      navigate('/courses');
      return;
    }
    setCourse(data);
    setLoading(false);
  };

  const applyRedeemCode = async () => {
    if (!redeemCode.trim()) {
      toast({ title: "Error", description: "Please enter a redeem code", variant: "destructive" });
      return;
    }

    setValidatingCode(true);
    try {
      const { data, error } = await supabase
        .from('redeem_codes')
        .select('*')
        .eq('code', redeemCode.trim().toUpperCase())
        .eq('is_used', false)
        .maybeSingle();

      if (error) throw error;

      if (!data) {
        toast({ title: "Invalid Code", description: "This redeem code is invalid or already used", variant: "destructive" });
        return;
      }

      setAppliedDiscount({ code: data.code, amount: data.amount });
      toast({ title: "Code Applied!", description: `₹${data.amount} discount applied` });
    } catch (error: any) {
      toast({ title: "Error", description: error.message, variant: "destructive" });
    } finally {
      setValidatingCode(false);
    }
  };

  const removeDiscount = () => {
    setAppliedDiscount(null);
    setRedeemCode("");
  };

  const getFinalPrice = () => {
    if (!course) return 0;
    if (appliedDiscount) {
      return Math.max(0, course.price - appliedDiscount.amount);
    }
    return course.price;
  };

  const handleOrder = async () => {
    if (!studentId || !course) return;

    setOrdering(true);
    try {
      // Use server-side RPC for atomic order creation with redeem code
      const { data: newOrderId, error } = await supabase.rpc('create_order_with_code', {
        _student_id: studentId,
        _course_id: course.id,
        _redeem_code: appliedDiscount?.code || null,
      });

      if (error) throw error;

      setOrderId(newOrderId);
      setSuccessOpen(true);
    } catch (error: any) {
      toast({ title: "Error", description: error.message, variant: "destructive" });
    } finally {
      setOrdering(false);
    }
  };

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="w-16 h-16 border-4 border-primary border-t-transparent rounded-full animate-spin" />
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-background to-primary/5 py-8 px-4">
      <div className="max-w-2xl mx-auto">
        <Button variant="ghost" onClick={() => navigate('/courses')} className="mb-6">
          <ArrowLeft className="w-4 h-4 mr-2" /> Back to Courses
        </Button>

        <div className="text-center mb-8">
          <div className="flex justify-center items-center gap-3 mb-4">
            <img src={logo} alt="Logo" className="w-16 h-16 object-contain" />
            <ShoppingCart className="w-10 h-10 text-primary" />
          </div>
          <h1 className="text-3xl font-bold text-primary">Course Order</h1>
          <p className="text-muted-foreground">Complete your enrollment</p>
        </div>

        {course && (
          <Card className="border-2 shadow-xl">
            {course.thumbnail_url && (
              <img
                src={course.thumbnail_url}
                alt={course.title}
                className="w-full h-48 object-cover rounded-t-lg"
                onError={(e) => (e.target as HTMLImageElement).src = "/placeholder.svg"}
              />
            )}
            <CardHeader>
              <div className="flex items-center justify-between">
                <CardTitle className="text-2xl">{course.title}</CardTitle>
                <Badge variant="outline">
                  {course.course_type === "online" ? (
                    <><Monitor className="w-3 h-3 mr-1" />Online</>
                  ) : (
                    <><Building className="w-3 h-3 mr-1" />Offline</>
                  )}
                </Badge>
              </div>
              <CardDescription>{course.description || "No description available"}</CardDescription>
            </CardHeader>
            <CardContent className="space-y-4">
              <div className="bg-muted/50 rounded-lg p-6">
                <div className="flex justify-between items-center mb-4">
                  <span className="text-muted-foreground">Course Price</span>
                  <span className={`text-3xl font-bold ${appliedDiscount ? 'text-muted-foreground line-through' : 'text-primary'}`}>
                    ₹{course.price}
                  </span>
                </div>
                {appliedDiscount && (
                  <div className="flex justify-between items-center mb-4 p-3 bg-green-50 dark:bg-green-950 rounded-lg border border-green-200 dark:border-green-800">
                    <div className="flex items-center gap-2">
                      <Tag className="w-4 h-4 text-green-600" />
                      <span className="text-green-700 dark:text-green-400">Discount ({appliedDiscount.code})</span>
                      <Button variant="ghost" size="sm" onClick={removeDiscount} className="h-6 px-2 text-xs">
                        Remove
                      </Button>
                    </div>
                    <span className="text-green-600 font-medium">-₹{appliedDiscount.amount}</span>
                  </div>
                )}
                {appliedDiscount && (
                  <div className="flex justify-between items-center mb-4">
                    <span className="font-medium">Final Price</span>
                    <span className="text-3xl font-bold text-primary">₹{getFinalPrice()}</span>
                  </div>
                )}
                <div className="text-sm text-muted-foreground space-y-2">
                  <p>• Lifetime access to course materials</p>
                  <p>• Certificate on completion</p>
                  <p>• Expert instructor support</p>
                </div>
              </div>

              {/* Redeem Code Section */}
              <div className="border rounded-lg p-4">
                <label className="text-sm font-medium mb-2 block">Have a redeem code?</label>
                <div className="flex gap-2">
                  <Input
                    placeholder="Enter code"
                    value={redeemCode}
                    onChange={(e) => setRedeemCode(e.target.value.toUpperCase())}
                    disabled={!!appliedDiscount || validatingCode}
                    className="uppercase"
                  />
                  <Button
                    variant="outline"
                    onClick={applyRedeemCode}
                    disabled={!!appliedDiscount || validatingCode || !redeemCode.trim()}
                  >
                    {validatingCode ? <Loader2 className="w-4 h-4 animate-spin" /> : "Apply"}
                  </Button>
                </div>
              </div>
            </CardContent>
            <CardFooter>
              <Button className="w-full" size="lg" onClick={handleOrder} disabled={ordering}>
                <ShoppingCart className="w-5 h-5 mr-2" />
                {ordering ? "Processing..." : "Place Order"}
              </Button>
            </CardFooter>
          </Card>
        )}

        <Dialog open={successOpen} onOpenChange={setSuccessOpen}>
          <DialogContent className="text-center">
            <DialogHeader>
              <div className="flex justify-center mb-4">
                <div className="w-20 h-20 rounded-full bg-green-100 flex items-center justify-center">
                  <CheckCircle className="w-10 h-10 text-green-600" />
                </div>
              </div>
              <DialogTitle className="text-2xl">Order Placed!</DialogTitle>
              <DialogDescription className="space-y-2">
                <p>Your order has been placed successfully.</p>
                <p className="font-mono text-sm bg-muted p-2 rounded">Order ID: {orderId.slice(0, 8)}</p>
                <p className="text-sm">Our team will contact you for payment details.</p>
              </DialogDescription>
            </DialogHeader>
            <div className="flex gap-2 mt-4">
              <Button variant="outline" className="flex-1" onClick={() => navigate('/courses')}>
                Browse More Courses
              </Button>
              <Button className="flex-1" onClick={() => navigate('/')}>
                Go Home
              </Button>
            </div>
          </DialogContent>
        </Dialog>
      </div>
    </div>
  );
};

export default CourseOrder;
