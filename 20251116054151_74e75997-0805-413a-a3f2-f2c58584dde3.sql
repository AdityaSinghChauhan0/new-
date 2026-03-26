import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { ArrowLeft, Upload, X, FileImage, FileVideo, Shield, CheckCircle, Copy, Home, Clock, Calendar } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { RadioGroup, RadioGroupItem } from "@/components/ui/radio-group";
import { Textarea } from "@/components/ui/textarea";
import { Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { useToast } from "@/hooks/use-toast";
import { supabase } from "@/integrations/supabase/client";
import { z } from "zod";
import logo from "@/assets/logo.png";

const MAX_FILE_SIZE = 10 * 1024 * 1024;

const countryCodes = [
  { code: "+91", country: "India" },
  { code: "+1", country: "USA" },
  { code: "+44", country: "UK" },
  { code: "+61", country: "Australia" },
  { code: "+86", country: "China" },
  { code: "+81", country: "Japan" },
  { code: "+49", country: "Germany" },
  { code: "+33", country: "France" },
];

const complaintSchema = z.object({
  name: z.string().min(2, "Name must be at least 2 characters").max(100),
  phone: z.string().length(10, "Phone number must be exactly 10 digits"),
  dateOfBirth: z.string().min(1, "Date of birth is required"),
  gender: z.enum(["male", "female", "other"]),
  country: z.string().min(1, "Country is required"),
  state: z.string().min(1, "State is required"),
  complaintType: z.enum(["women_children", "financial_fraud", "other_cyber_crime"]),
});

const RegisterComplaint = () => {
  const navigate = useNavigate();
  const { toast } = useToast();
  const [loading, setLoading] = useState(false);
  const [imageFile, setImageFile] = useState<File | null>(null);
  const [videoFile, setVideoFile] = useState<File | null>(null);
  const [successDialogOpen, setSuccessDialogOpen] = useState(false);
  const [trackingNumber, setTrackingNumber] = useState("");
  const [countryCode, setCountryCode] = useState("+91");
  
  const [formData, setFormData] = useState({
    name: "",
    phone: "",
    dateOfBirth: "",
    gender: "",
    country: "",
    state: "",
    complaintType: "",
    incidentDate: "",
    incidentTime: "",
    comment: "",
    otherCrimeDetails: "",
  });

  const handleInputChange = (field: string, value: string) => {
    if (field === "phone") {
      value = value.replace(/\D/g, "").slice(0, 10);
    }
    setFormData(prev => ({ ...prev, [field]: value }));
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>, type: 'image' | 'video') => {
    const file = e.target.files?.[0];
    if (!file) return;

    if (file.size > MAX_FILE_SIZE) {
      toast({
        title: "File too large",
        description: "Maximum file size is 10MB",
        variant: "destructive",
      });
      return;
    }

    const allowedImageExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
    const allowedVideoExts = ['.mp4', '.mov', '.avi', '.webm', '.mkv'];
    const fileExt = '.' + file.name.split('.').pop()?.toLowerCase();

    if (type === 'image') {
      if (!file.type.startsWith('image/') || !allowedImageExts.includes(fileExt)) {
        toast({
          title: "Invalid file type",
          description: "Please upload a valid image file (JPG, PNG, GIF, WebP, BMP)",
          variant: "destructive",
        });
        return;
      }
      // Block SVG to prevent XSS
      if (fileExt === '.svg' || file.type === 'image/svg+xml') {
        toast({
          title: "Invalid file type",
          description: "SVG files are not allowed for security reasons",
          variant: "destructive",
        });
        return;
      }
      setImageFile(file);
    } else {
      if (!file.type.startsWith('video/') || !allowedVideoExts.includes(fileExt)) {
        toast({
          title: "Invalid file type",
          description: "Please upload a valid video file (MP4, MOV, AVI, WebM, MKV)",
          variant: "destructive",
        });
        return;
      }
      setVideoFile(file);
    }
  };

  const uploadFile = async (file: File, folder: string): Promise<string | null> => {
    const fileName = `${folder}/${Date.now()}-${file.name}`;
    const { data, error } = await supabase.storage
      .from('complaint-files')
      .upload(fileName, file);

    if (error) {
      console.error('Upload error:', error);
      return null;
    }

    const { data: { publicUrl } } = supabase.storage
      .from('complaint-files')
      .getPublicUrl(fileName);

    return publicUrl;
  };

  const copyTrackingNumber = () => {
    navigator.clipboard.writeText(trackingNumber);
    toast({
      title: "Copied!",
      description: "Tracking number copied to clipboard",
    });
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    try {
      complaintSchema.parse(formData);
      
      setLoading(true);

      let imageUrl = null;
      let videoUrl = null;

      if (imageFile) {
        imageUrl = await uploadFile(imageFile, 'images');
        if (!imageUrl) {
          throw new Error('Failed to upload image');
        }
      }

      if (videoFile) {
        videoUrl = await uploadFile(videoFile, 'videos');
        if (!videoUrl) {
          throw new Error('Failed to upload video');
        }
      }

      const commentWithOther = formData.complaintType === "other_cyber_crime" && formData.otherCrimeDetails
        ? `[Other Cyber Crime Details]: ${formData.otherCrimeDetails}\n\n${formData.comment}`
        : formData.comment;

      const { data, error } = await supabase
        .from('complaints')
        .insert({
          name: formData.name,
          phone: formData.phone,
          date_of_birth: formData.dateOfBirth,
          gender: formData.gender,
          country: formData.country,
          state: formData.state,
          complaint_type: formData.complaintType as "women_children" | "financial_fraud" | "other_cyber_crime",
          country_code: countryCode,
          incident_date: formData.incidentDate || null,
          incident_time: formData.incidentTime || null,
          comment: commentWithOther || null,
          image_url: imageUrl,
          video_url: videoUrl,
        })
        .select('tracking_number')
        .single();

      if (error) throw error;

      setTrackingNumber(data.tracking_number || "");
      setSuccessDialogOpen(true);
    } catch (error) {
      if (error instanceof z.ZodError) {
        toast({
          title: "Validation Error",
          description: error.errors[0].message,
          variant: "destructive",
        });
      } else {
        toast({
          title: "Error",
          description: "Failed to submit complaint. Please try again.",
          variant: "destructive",
        });
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-background to-primary/5">
      <div className="max-w-5xl mx-auto py-8 px-4">
        <Button variant="ghost" onClick={() => navigate('/')} className="mb-6 hover:bg-primary/10 group btn-ripple">
          <ArrowLeft className="w-4 h-4 mr-2 group-hover:-translate-x-1 transition-transform" /> Back to Home
        </Button>

        <div className="text-center mb-8">
          <div className="flex justify-center items-center gap-4 mb-6">
            <img src={logo} alt="Cyber Suraksha Logo" className="w-20 h-20 object-contain" />
            <Shield className="w-16 h-16 text-primary animate-float" />
          </div>
          <h1 className="text-4xl md:text-5xl font-bold text-primary mb-3">Register Complaint</h1>
          <p className="text-lg text-muted-foreground max-w-2xl mx-auto">
            Report cyber crimes and scams. Your information is secure and confidential.
          </p>
        </div>

        <Card className="border-2 shadow-lg">
          <CardHeader className="bg-gradient-to-r from-primary/5 to-secondary/5">
            <CardTitle className="text-2xl">Complaint Information</CardTitle>
            <CardDescription className="text-base">Please fill in all required fields marked with *</CardDescription>
          </CardHeader>
          <CardContent className="pt-6">
            <form onSubmit={handleSubmit} className="space-y-8">
              {/* Personal Details Section */}
              <div>
                <h3 className="text-lg font-semibold mb-4 flex items-center gap-2 text-primary">
                  <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
                    <span className="text-sm font-bold">1</span>
                  </div>
                  Personal Details
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-2">
                    <Label htmlFor="name">Full Name *</Label>
                    <Input
                      id="name"
                      placeholder="Enter your full name"
                      value={formData.name}
                      onChange={(e) => handleInputChange('name', e.target.value)}
                      className="border-2"
                      required
                    />
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="phone">Phone Number *</Label>
                    <div className="flex gap-2">
                      <Select value={countryCode} onValueChange={setCountryCode}>
                        <SelectTrigger className="w-28 border-2">
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          {countryCodes.map(c => (
                            <SelectItem key={c.code} value={c.code}>{c.code} {c.country}</SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                      <Input
                        id="phone"
                        type="tel"
                        placeholder="1234567890"
                        value={formData.phone}
                        onChange={(e) => handleInputChange('phone', e.target.value)}
                        className="border-2 flex-1"
                        maxLength={10}
                        required
                      />
                    </div>
                    <p className="text-xs text-muted-foreground">{formData.phone.length}/10 digits</p>
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="dob">Date of Birth *</Label>
                    <Input
                      id="dob"
                      type="date"
                      value={formData.dateOfBirth}
                      onChange={(e) => handleInputChange('dateOfBirth', e.target.value)}
                      className="border-2"
                      required
                    />
                  </div>

                  <div className="space-y-2">
                    <Label>Gender *</Label>
                    <RadioGroup
                      value={formData.gender}
                      onValueChange={(value) => handleInputChange('gender', value)}
                      className="flex gap-4 pt-2"
                    >
                      <div className="flex items-center space-x-2">
                        <RadioGroupItem value="male" id="male" />
                        <Label htmlFor="male" className="cursor-pointer font-normal">Male</Label>
                      </div>
                      <div className="flex items-center space-x-2">
                        <RadioGroupItem value="female" id="female" />
                        <Label htmlFor="female" className="cursor-pointer font-normal">Female</Label>
                      </div>
                      <div className="flex items-center space-x-2">
                        <RadioGroupItem value="other" id="other" />
                        <Label htmlFor="other" className="cursor-pointer font-normal">Other</Label>
                      </div>
                    </RadioGroup>
                  </div>
                </div>
              </div>

              {/* Location Section */}
              <div>
                <h3 className="text-lg font-semibold mb-4 flex items-center gap-2 text-primary">
                  <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
                    <span className="text-sm font-bold">2</span>
                  </div>
                  Location Details
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-2">
                    <Label htmlFor="country">Country *</Label>
                    <Select value={formData.country} onValueChange={(value) => handleInputChange('country', value)}>
                      <SelectTrigger className="border-2">
                        <SelectValue placeholder="Select country" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="india">India</SelectItem>
                        <SelectItem value="usa">United States</SelectItem>
                        <SelectItem value="uk">United Kingdom</SelectItem>
                        <SelectItem value="canada">Canada</SelectItem>
                        <SelectItem value="australia">Australia</SelectItem>
                        <SelectItem value="other">Other</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="state">State/Province *</Label>
                    <Input
                      id="state"
                      placeholder="Enter your state"
                      value={formData.state}
                      onChange={(e) => handleInputChange('state', e.target.value)}
                      className="border-2"
                      required
                    />
                  </div>
                </div>
              </div>

              {/* Incident Details */}
              <div>
                <h3 className="text-lg font-semibold mb-4 flex items-center gap-2 text-primary">
                  <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
                    <span className="text-sm font-bold">3</span>
                  </div>
                  Incident Details
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-2">
                    <Label htmlFor="incidentDate">Incident Date</Label>
                    <div className="relative">
                      <Calendar className="absolute left-3 top-3 w-4 h-4 text-muted-foreground" />
                      <Input
                        id="incidentDate"
                        type="date"
                        value={formData.incidentDate}
                        onChange={(e) => handleInputChange('incidentDate', e.target.value)}
                        className="border-2 pl-10"
                      />
                    </div>
                  </div>

                  <div className="space-y-2">
                    <Label htmlFor="incidentTime">Incident Time</Label>
                    <div className="relative">
                      <Clock className="absolute left-3 top-3 w-4 h-4 text-muted-foreground" />
                      <Input
                        id="incidentTime"
                        type="time"
                        value={formData.incidentTime}
                        onChange={(e) => handleInputChange('incidentTime', e.target.value)}
                        className="border-2 pl-10"
                      />
                    </div>
                  </div>
                </div>
              </div>

              {/* Complaint Type Section */}
              <div>
                <h3 className="text-lg font-semibold mb-4 flex items-center gap-2 text-primary">
                  <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
                    <span className="text-sm font-bold">4</span>
                  </div>
                  Complaint Type
                </h3>
                <div className="space-y-4">
                  <div className="space-y-2">
                    <Label htmlFor="complaintType">Type of Complaint *</Label>
                    <Select value={formData.complaintType} onValueChange={(value) => handleInputChange('complaintType', value)}>
                      <SelectTrigger className="border-2">
                        <SelectValue placeholder="Select complaint type" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="women_children">Women/Children Related Crime</SelectItem>
                        <SelectItem value="financial_fraud">Financial Fraud</SelectItem>
                        <SelectItem value="other_cyber_crime">Other Cyber Crime</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>

                  {formData.complaintType === "other_cyber_crime" && (
                    <div className="space-y-2 animate-in slide-in-from-top-2">
                      <Label htmlFor="otherCrimeDetails">Please describe the cyber crime *</Label>
                      <Textarea
                        id="otherCrimeDetails"
                        placeholder="Describe the type of cyber crime you experienced..."
                        value={formData.otherCrimeDetails}
                        onChange={(e) => handleInputChange('otherCrimeDetails', e.target.value)}
                        className="border-2 min-h-24"
                        required
                      />
                    </div>
                  )}

                  <div className="space-y-2">
                    <Label htmlFor="comment">Additional Comments (Max 500 words)</Label>
                    <Textarea
                      id="comment"
                      placeholder="Provide any additional details about the incident..."
                      value={formData.comment}
                      onChange={(e) => {
                        const words = e.target.value.split(/\s+/).filter(Boolean);
                        if (words.length <= 500) {
                          handleInputChange('comment', e.target.value);
                        }
                      }}
                      className="border-2 min-h-32"
                    />
                    <p className="text-xs text-muted-foreground">
                      {formData.comment.split(/\s+/).filter(Boolean).length}/500 words
                    </p>
                  </div>
                </div>
              </div>

              {/* Evidence Upload Section */}
              <div>
                <h3 className="text-lg font-semibold mb-4 flex items-center gap-2 text-primary">
                  <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
                    <span className="text-sm font-bold">5</span>
                  </div>
                  Evidence (Optional)
                </h3>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-2">
                    <Label>Upload Image (Max 10MB)</Label>
                    <div className="relative">
                      <Input
                        type="file"
                        accept="image/*"
                        onChange={(e) => handleFileChange(e, 'image')}
                        className="hidden"
                        id="image-upload"
                      />
                      <Label
                        htmlFor="image-upload"
                        className="flex flex-col items-center justify-center w-full h-32 border-2 border-dashed rounded-lg cursor-pointer hover:bg-accent/50 transition-colors"
                      >
                        {imageFile ? (
                          <div className="flex items-center gap-2">
                            <FileImage className="w-8 h-8 text-primary" />
                            <span className="text-sm font-medium">{imageFile.name}</span>
                            <Button
                              type="button"
                              variant="ghost"
                              size="sm"
                              onClick={(e) => { e.preventDefault(); setImageFile(null); }}
                            >
                              <X className="w-4 h-4" />
                            </Button>
                          </div>
                        ) : (
                          <>
                            <Upload className="w-10 h-10 text-muted-foreground mb-2" />
                            <span className="text-sm text-muted-foreground">Click to upload image</span>
                          </>
                        )}
                      </Label>
                    </div>
                  </div>

                  <div className="space-y-2">
                    <Label>Upload Video (Max 10MB)</Label>
                    <div className="relative">
                      <Input
                        type="file"
                        accept="video/*"
                        onChange={(e) => handleFileChange(e, 'video')}
                        className="hidden"
                        id="video-upload"
                      />
                      <Label
                        htmlFor="video-upload"
                        className="flex flex-col items-center justify-center w-full h-32 border-2 border-dashed rounded-lg cursor-pointer hover:bg-accent/50 transition-colors"
                      >
                        {videoFile ? (
                          <div className="flex items-center gap-2">
                            <FileVideo className="w-8 h-8 text-primary" />
                            <span className="text-sm font-medium">{videoFile.name}</span>
                            <Button
                              type="button"
                              variant="ghost"
                              size="sm"
                              onClick={(e) => { e.preventDefault(); setVideoFile(null); }}
                            >
                              <X className="w-4 h-4" />
                            </Button>
                          </div>
                        ) : (
                          <>
                            <Upload className="w-10 h-10 text-muted-foreground mb-2" />
                            <span className="text-sm text-muted-foreground">Click to upload video</span>
                          </>
                        )}
                      </Label>
                    </div>
                  </div>
                </div>
              </div>

              <Button type="submit" className="w-full h-12 text-lg" disabled={loading}>
                {loading ? (
                  <div className="flex items-center gap-2">
                    <div className="w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
                    Submitting...
                  </div>
                ) : (
                  <>
                    <Shield className="w-5 h-5 mr-2" />
                    Submit Complaint
                  </>
                )}
              </Button>
            </form>
          </CardContent>
        </Card>

        <Dialog open={successDialogOpen} onOpenChange={setSuccessDialogOpen}>
          <DialogContent className="sm:max-w-md">
            <DialogHeader className="text-center space-y-4">
              <div className="flex justify-center">
                <div className="w-20 h-20 rounded-full bg-green-100 flex items-center justify-center animate-bounce-subtle">
                  <CheckCircle className="w-12 h-12 text-green-600" />
                </div>
              </div>
              <DialogTitle className="text-2xl text-green-600">Complaint Submitted!</DialogTitle>
              <DialogDescription className="text-base">
                Your complaint has been successfully registered. Please save your tracking number for future reference.
              </DialogDescription>
            </DialogHeader>
            <div className="space-y-4 py-4">
              <div className="bg-muted p-4 rounded-lg text-center">
                <p className="text-sm text-muted-foreground mb-2">Your Tracking Number</p>
                <div className="flex items-center justify-center gap-2">
                  <span className="text-2xl font-mono font-bold text-primary">{trackingNumber}</span>
                  <Button variant="ghost" size="sm" onClick={copyTrackingNumber} className="hover:bg-primary/10">
                    <Copy className="w-4 h-4" />
                  </Button>
                </div>
              </div>
              <div className="flex gap-2">
                <Button variant="outline" className="flex-1" onClick={() => navigate('/track-complaint')}>
                  Track Status
                </Button>
                <Button className="flex-1" onClick={() => navigate('/')}>
                  <Home className="w-4 h-4 mr-2" /> Go Home
                </Button>
              </div>
            </div>
          </DialogContent>
        </Dialog>
      </div>
    </div>
  );
};

export default RegisterComplaint;
