import { useEffect, useState } from "react";
import { ArrowLeft, GraduationCap, Monitor, Users, BookOpen, Award, Clock, Building, LogOut, User } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle, CardFooter } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { useNavigate, Link } from "react-router-dom";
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
  is_active: boolean;
}

const Courses = () => {
  const navigate = useNavigate();
  const [courses, setCourses] = useState<Course[]>([]);
  const [loading, setLoading] = useState(true);
  const [activeTab, setActiveTab] = useState("online");
  const [user, setUser] = useState<SupabaseUser | null>(null);
  const [session, setSession] = useState<Session | null>(null);
  const [studentName, setStudentName] = useState("");
  const [studentId, setStudentId] = useState<string | null>(null);

  useEffect(() => {
    // Set up auth state listener
    const { data: { subscription } } = supabase.auth.onAuthStateChange(
      (event, session) => {
        setSession(session);
        setUser(session?.user ?? null);
        
        if (session?.user) {
          // Defer Supabase call with setTimeout to prevent deadlock
          setTimeout(() => {
            fetchStudentInfo(session.user.id);
          }, 0);
        } else {
          setStudentName("");
          setStudentId(null);
        }
      }
    );

    // Check for existing session
    supabase.auth.getSession().then(({ data: { session } }) => {
      setSession(session);
      setUser(session?.user ?? null);
      
      if (session?.user) {
        fetchStudentInfo(session.user.id);
      }
    });

    fetchCourses();

    return () => subscription.unsubscribe();
  }, []);

  const fetchStudentInfo = async (userId: string) => {
    const { data: student } = await supabase
      .from('students')
      .select('id, first_name, last_name')
      .eq('user_id', userId)
      .maybeSingle();
    
    if (student) {
      setStudentName(`${student.first_name} ${student.last_name}`);
      setStudentId(student.id);
    }
  };

  const fetchCourses = async () => {
    const { data } = await supabase
      .from('courses')
      .select('*')
      .eq('is_active', true)
      .order('created_at', { ascending: false });
    
    if (data) setCourses(data);
    setLoading(false);
  };

  const handleLogout = async () => {
    await supabase.auth.signOut();
    setStudentName("");
    setStudentId(null);
  };

  const handleCourseClick = (courseId: string) => {
    if (user && studentId) {
      navigate(`/course-order/${courseId}`);
    } else {
      navigate(`/student/register?courseId=${courseId}`);
    }
  };

  const onlineCourses = courses.filter(c => c.course_type === "online");
  const offlineCourses = courses.filter(c => c.course_type === "offline");

  const CourseCard = ({ course }: { course: Course }) => (
    <Card className="border-2 hover:shadow-lg transition-all cursor-pointer group" onClick={() => handleCourseClick(course.id)}>
      {course.thumbnail_url ? (
        <img
          src={course.thumbnail_url}
          alt={course.title}
          className="w-full h-40 object-cover rounded-t-lg group-hover:opacity-90 transition-opacity"
          onError={(e) => (e.target as HTMLImageElement).src = "/placeholder.svg"}
        />
      ) : (
        <div className="w-full h-40 bg-gradient-to-br from-primary/20 to-secondary/20 rounded-t-lg flex items-center justify-center">
          <BookOpen className="w-16 h-16 text-primary/50" />
        </div>
      )}
      <CardHeader className="pb-2">
        <div className="flex items-center justify-between">
          <Badge variant="outline">
            {course.course_type === "online" ? (
              <><Monitor className="w-3 h-3 mr-1" />Online</>
            ) : (
              <><Building className="w-3 h-3 mr-1" />Offline</>
            )}
          </Badge>
        </div>
        <CardTitle className="line-clamp-1">{course.title}</CardTitle>
        <CardDescription className="line-clamp-2">{course.description || "No description"}</CardDescription>
      </CardHeader>
      <CardFooter className="flex justify-between items-center">
        <span className="text-2xl font-bold text-primary">₹{course.price}</span>
        <Button size="sm">Enroll Now</Button>
      </CardFooter>
    </Card>
  );

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-background to-secondary/5">
      <div className="max-w-6xl mx-auto py-8 px-4">
        <div className="flex items-center justify-between mb-6">
          <Button variant="ghost" onClick={() => navigate('/')} className="hover:bg-primary/10">
            <ArrowLeft className="w-4 h-4 mr-2" /> Back to Home
          </Button>
          <div className="flex items-center gap-2">
            {user && studentId ? (
              <>
                <Button 
                  variant="secondary" 
                  size="sm" 
                  onClick={() => navigate('/student/profile')}
                  className="py-2 px-3"
                >
                  <User className="w-4 h-4 mr-2" />{studentName}
                </Button>
                <Button variant="outline" size="sm" onClick={handleLogout}>
                  <LogOut className="w-4 h-4 mr-2" />Logout
                </Button>
              </>
            ) : (
              <>
                <Link to="/student/login">
                  <Button variant="outline" size="sm">Login</Button>
                </Link>
                <Link to="/student/register">
                  <Button size="sm">Register</Button>
                </Link>
              </>
            )}
          </div>
        </div>

        <div className="text-center mb-12">
          <div className="flex justify-center items-center gap-4 mb-6">
            <img src={logo} alt="Cyber Suraksha Logo" className="w-20 h-20 object-contain" />
            <GraduationCap className="w-16 h-16 text-primary" />
          </div>
          <h1 className="text-4xl md:text-5xl font-bold text-primary mb-4">Cyber Security Courses</h1>
          <p className="text-lg text-muted-foreground max-w-2xl mx-auto">
            Enhance your knowledge and protect yourself from cyber threats with our expert-led training programs
          </p>
        </div>

        {loading ? (
          <div className="flex justify-center py-12">
            <div className="w-12 h-12 border-4 border-primary border-t-transparent rounded-full animate-spin" />
          </div>
        ) : courses.length === 0 ? (
          <Card className="border-2 shadow-lg overflow-hidden">
            <div className="h-2 bg-gradient-to-r from-primary via-secondary to-primary"></div>
            <CardContent className="p-8 md:p-12">
              <div className="text-center space-y-6">
                <div className="flex justify-center">
                  <div className="w-20 h-20 rounded-full bg-gradient-to-br from-primary to-secondary flex items-center justify-center shadow-lg">
                    <Clock className="w-10 h-10 text-white" />
                  </div>
                </div>
                <div>
                  <h2 className="text-3xl font-bold text-primary mb-3">Coming Soon</h2>
                  <p className="text-muted-foreground text-lg max-w-2xl mx-auto">
                    We're preparing comprehensive courses to help you stay safe online. Be the first to know when we launch!
                  </p>
                </div>
              </div>
            </CardContent>
          </Card>
        ) : (
          <Tabs value={activeTab} onValueChange={setActiveTab} className="w-full">
            <TabsList className="grid w-full max-w-md mx-auto grid-cols-2 mb-8">
              <TabsTrigger value="online" className="flex items-center gap-2">
                <Monitor className="w-4 h-4" /> Online Courses ({onlineCourses.length})
              </TabsTrigger>
              <TabsTrigger value="offline" className="flex items-center gap-2">
                <Building className="w-4 h-4" /> Offline Courses ({offlineCourses.length})
              </TabsTrigger>
            </TabsList>

            <TabsContent value="online">
              {onlineCourses.length === 0 ? (
                <div className="text-center py-12 text-muted-foreground">
                  <Monitor className="w-16 h-16 mx-auto mb-4 opacity-50" />
                  <p className="text-lg">No online courses available yet</p>
                </div>
              ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                  {onlineCourses.map(course => <CourseCard key={course.id} course={course} />)}
                </div>
              )}
            </TabsContent>

            <TabsContent value="offline">
              {offlineCourses.length === 0 ? (
                <div className="text-center py-12 text-muted-foreground">
                  <Building className="w-16 h-16 mx-auto mb-4 opacity-50" />
                  <p className="text-lg">No offline courses available yet</p>
                </div>
              ) : (
                <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                  {offlineCourses.map(course => <CourseCard key={course.id} course={course} />)}
                </div>
              )}
            </TabsContent>
          </Tabs>
        )}

        <div className="mt-12 grid grid-cols-1 md:grid-cols-3 gap-4">
          <Card className="border bg-card/50">
            <CardContent className="p-6 text-center">
              <Award className="w-10 h-10 text-primary mx-auto mb-3" />
              <h3 className="font-semibold mb-2">Expert Instructors</h3>
              <p className="text-sm text-muted-foreground">Learn from industry professionals</p>
            </CardContent>
          </Card>
          <Card className="border bg-card/50">
            <CardContent className="p-6 text-center">
              <BookOpen className="w-10 h-10 text-primary mx-auto mb-3" />
              <h3 className="font-semibold mb-2">Comprehensive Content</h3>
              <p className="text-sm text-muted-foreground">From basics to advanced topics</p>
            </CardContent>
          </Card>
          <Card className="border bg-card/50">
            <CardContent className="p-6 text-center">
              <GraduationCap className="w-10 h-10 text-primary mx-auto mb-3" />
              <h3 className="font-semibold mb-2">Certification</h3>
              <p className="text-sm text-muted-foreground">Get certified upon completion</p>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
};

export default Courses;
