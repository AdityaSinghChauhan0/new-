import { useState } from "react";
import { Search, ArrowLeft, FileText, Calendar, User, Phone, MapPin, AlertCircle } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Badge } from "@/components/ui/badge";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import { useNavigate } from "react-router-dom";
import logo from "@/assets/logo.png";

interface Complaint {
  id: string;
  name: string;
  phone: string;
  date_of_birth: string;
  gender: string;
  country: string;
  state: string;
  complaint_type: string;
  status: string;
  image_url: string | null;
  video_url: string | null;
  admin_notes: string | null;
  tracking_number: string | null;
  created_at: string;
}

const TrackComplaint = () => {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [trackingNumber, setTrackingNumber] = useState("");
  const [complaint, setComplaint] = useState<Complaint | null>(null);
  const [loading, setLoading] = useState(false);
  const [searched, setSearched] = useState(false);

  const handleSearch = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (!trackingNumber.trim()) {
      toast({
        title: "Invalid Input",
        description: "Please enter a tracking number",
        variant: "destructive",
      });
      return;
    }

    setLoading(true);
    setSearched(true);

    try {
      const { data, error } = await supabase
        .from('complaints')
        .select('*')
        .eq('tracking_number', trackingNumber.toUpperCase())
        .maybeSingle();

      if (error) throw error;

      if (!data) {
        toast({
          title: "Not Found",
          description: "No complaint found with this tracking number",
          variant: "destructive",
        });
        setComplaint(null);
        return;
      }

      setComplaint(data);
      toast({
        title: "Success",
        description: "Complaint found",
      });
    } catch (error) {
      console.error('Error searching complaint:', error);
      toast({
        title: "Error",
        description: "Failed to search complaint",
        variant: "destructive",
      });
    } finally {
      setLoading(false);
    }
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'pending':
        return 'bg-destructive/10 text-destructive';
      case 'reviewed':
        return 'bg-secondary/10 text-secondary';
      case 'resolved':
        return 'bg-primary/10 text-primary';
      default:
        return 'bg-muted';
    }
  };

  const formatComplaintType = (type: string) => {
    return type.split('_').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join(' ');
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-cyber-light/10 to-background">
      {/* Header */}
      <header className="py-8 px-4 border-b bg-card/50 backdrop-blur-sm">
        <div className="max-w-4xl mx-auto">
          <Button
            variant="ghost"
            onClick={() => navigate('/')}
            className="mb-6"
          >
            <ArrowLeft className="w-4 h-4 mr-2" />
            Back to Home
          </Button>
          <div className="flex items-center gap-4 mb-4">
            <img src={logo} alt="Logo" className="w-16 h-16 object-contain" />
            <div>
              <h1 className="text-3xl md:text-4xl font-bold bg-gradient-to-r from-primary to-secondary bg-clip-text text-transparent">
                Track Your Complaint
              </h1>
              <p className="text-muted-foreground mt-1">
                Enter your tracking number to check complaint status
              </p>
            </div>
          </div>
        </div>
      </header>

      <main className="max-w-4xl mx-auto px-4 py-8 space-y-8">
        {/* Search Section */}
        <Card className="border-2 border-primary/20 shadow-[var(--shadow-cyber)]">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <Search className="w-5 h-5" />
              Search Complaint
            </CardTitle>
          </CardHeader>
          <CardContent>
            <form onSubmit={handleSearch} className="space-y-4">
              <div>
                <Label htmlFor="trackingNumber">Tracking Number</Label>
                <div className="flex gap-2 mt-2">
                  <Input
                    id="trackingNumber"
                    placeholder="e.g., CS20251116123456"
                    value={trackingNumber}
                    onChange={(e) => setTrackingNumber(e.target.value.toUpperCase())}
                    className="flex-1 font-mono"
                    disabled={loading}
                  />
                  <Button type="submit" disabled={loading} className="gap-2">
                    {loading ? (
                      <>
                        <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin" />
                        Searching...
                      </>
                    ) : (
                      <>
                        <Search className="w-4 h-4" />
                        Search
                      </>
                    )}
                  </Button>
                </div>
              </div>
              <p className="text-sm text-muted-foreground">
                <AlertCircle className="w-4 h-4 inline mr-1" />
                Your tracking number was provided when you registered your complaint
              </p>
            </form>
          </CardContent>
        </Card>

        {/* Results Section */}
        {searched && !complaint && !loading && (
          <Card className="border-2 border-muted">
            <CardContent className="py-12 text-center">
              <FileText className="w-16 h-16 text-muted-foreground mx-auto mb-4" />
              <h3 className="text-xl font-semibold mb-2">No Complaint Found</h3>
              <p className="text-muted-foreground">
                Please check your tracking number and try again
              </p>
            </CardContent>
          </Card>
        )}

        {complaint && (
          <div className="space-y-6">
            {/* Status Card */}
            <Card className="border-2 border-primary/20 shadow-[var(--shadow-card)]">
              <CardHeader>
                <div className="flex items-center justify-between">
                  <CardTitle>Complaint Status</CardTitle>
                  <Badge className={`${getStatusColor(complaint.status)} text-lg px-4 py-1`}>
                    {complaint.status.toUpperCase()}
                  </Badge>
                </div>
              </CardHeader>
              <CardContent>
                <div className="space-y-4">
                  <div className="flex items-center gap-2 text-muted-foreground">
                    <FileText className="w-5 h-5" />
                    <span className="font-mono text-sm">{complaint.tracking_number}</span>
                  </div>
                  <div className="flex items-center gap-2 text-muted-foreground">
                    <Calendar className="w-5 h-5" />
                    <span>Registered on {new Date(complaint.created_at).toLocaleDateString()}</span>
                  </div>
                </div>
              </CardContent>
            </Card>

            {/* Complaint Details */}
            <Card className="border-2 shadow-[var(--shadow-card)]">
              <CardHeader>
                <CardTitle>Complaint Details</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="grid md:grid-cols-2 gap-6">
                  <div className="space-y-4">
                    <div className="flex items-start gap-3">
                      <User className="w-5 h-5 text-primary mt-0.5" />
                      <div>
                        <Label className="text-muted-foreground text-xs">Name</Label>
                        <p className="font-medium">{complaint.name}</p>
                      </div>
                    </div>
                    <div className="flex items-start gap-3">
                      <Phone className="w-5 h-5 text-primary mt-0.5" />
                      <div>
                        <Label className="text-muted-foreground text-xs">Phone</Label>
                        <p className="font-medium">{complaint.phone}</p>
                      </div>
                    </div>
                    <div className="flex items-start gap-3">
                      <MapPin className="w-5 h-5 text-primary mt-0.5" />
                      <div>
                        <Label className="text-muted-foreground text-xs">Location</Label>
                        <p className="font-medium">{complaint.state}, {complaint.country}</p>
                      </div>
                    </div>
                  </div>
                  <div className="space-y-4">
                    <div>
                      <Label className="text-muted-foreground text-xs">Gender</Label>
                      <p className="font-medium capitalize">{complaint.gender}</p>
                    </div>
                    <div>
                      <Label className="text-muted-foreground text-xs">Date of Birth</Label>
                      <p className="font-medium">{new Date(complaint.date_of_birth).toLocaleDateString()}</p>
                    </div>
                    <div>
                      <Label className="text-muted-foreground text-xs">Complaint Type</Label>
                      <p className="font-medium">{formatComplaintType(complaint.complaint_type)}</p>
                    </div>
                  </div>
                </div>

                {complaint.admin_notes && (
                  <div className="mt-6 p-4 bg-muted rounded-lg">
                    <Label className="text-muted-foreground text-xs">Admin Notes</Label>
                    <p className="mt-2 text-sm">{complaint.admin_notes}</p>
                  </div>
                )}
              </CardContent>
            </Card>

            {/* Status Timeline */}
            <Card className="border-2 shadow-[var(--shadow-card)]">
              <CardHeader>
                <CardTitle>Status Timeline</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="space-y-4">
                  <div className="flex items-start gap-4">
                    <div className={`w-3 h-3 rounded-full mt-1 ${complaint.status === 'pending' ? 'bg-primary' : 'bg-muted'}`} />
                    <div className="flex-1">
                      <p className="font-medium">Complaint Registered</p>
                      <p className="text-sm text-muted-foreground">Your complaint has been received</p>
                    </div>
                  </div>
                  <div className="flex items-start gap-4">
                    <div className={`w-3 h-3 rounded-full mt-1 ${complaint.status === 'reviewed' || complaint.status === 'resolved' ? 'bg-primary' : 'bg-muted'}`} />
                    <div className="flex-1">
                      <p className="font-medium">Under Review</p>
                      <p className="text-sm text-muted-foreground">Our team is reviewing your complaint</p>
                    </div>
                  </div>
                  <div className="flex items-start gap-4">
                    <div className={`w-3 h-3 rounded-full mt-1 ${complaint.status === 'resolved' ? 'bg-primary' : 'bg-muted'}`} />
                    <div className="flex-1">
                      <p className="font-medium">Resolved</p>
                      <p className="text-sm text-muted-foreground">Complaint has been resolved</p>
                    </div>
                  </div>
                </div>
              </CardContent>
            </Card>
          </div>
        )}
      </main>
    </div>
  );
};

export default TrackComplaint;
