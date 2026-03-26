import { Shield, FileText, GraduationCap, Instagram, Twitter, Search } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Link } from "react-router-dom";
import logo from "@/assets/logo.png";

const Index = () => {
  const actionCards = [
  {
    icon: FileText,
    title: "Register Complaint",
    description: "Report cyber crimes and scams",
    buttonText: "Get Started",
    link: "/register-complaint",
    bgColor: "bg-gradient-to-br from-primary to-primary/80"
  },
  {
    icon: Search,
    title: "Track Complaint",
    description: "Check your complaint status",
    buttonText: "Track Now",
    link: "/track-complaint",
    bgColor: "bg-gradient-to-br from-secondary to-secondary/80"
  },
  {
    icon: GraduationCap,
    title: "Courses",
    description: "Learn about cyber security",
    buttonText: "Get Started",
    link: "/courses",
    bgColor: "bg-gradient-to-br from-cyber-cyan to-cyber-cyan/80"
  },
  {
    icon: Instagram,
    title: "Instagram",
    description: "Follow us for updates",
    buttonText: "Visit",
    link: "https://www.instagram.com/cyber_suraksha_for_scam/",
    bgColor: "bg-gradient-to-br from-purple-500 to-pink-500",
    external: true
  },
  {
    icon: Twitter,
    title: "Twitter",
    description: "Connect with us on X",
    buttonText: "Visit",
    link: "https://x.com/cyber_suraksha_",
    bgColor: "bg-gradient-to-br from-sky-500 to-blue-600",
    external: true
  },
  {
    icon: Shield,
    title: "National Cyber Crime Portal",
    description: "Official government portal",
    buttonText: "Visit",
    link: "https://cybercrime.gov.in/",
    bgColor: "bg-gradient-to-br from-destructive to-destructive/80",
    external: true
  }];


  return (
    <div className="min-h-screen bg-gradient-to-br from-background via-cyber-light/10 to-background">
      <header className="py-16 px-4 text-center bg-gradient-to-b from-primary/5 via-secondary/5 to-transparent">
        <div className="max-w-4xl mx-auto">
          <img src={logo} alt="Cyber Suraksha Logo" className="w-32 h-32 mx-auto mb-6 object-contain drop-shadow-xl animate-float" />
          <h1 className="text-4xl md:text-6xl font-bold bg-gradient-to-r from-primary via-secondary to-primary bg-clip-text text-transparent mb-4 animate-fade-in">
            Cyber Suraksha for Scam
          </h1>
          <p className="text-lg md:text-xl text-muted-foreground max-w-2xl mx-auto animate-fade-in" style={{ animationDelay: '0.1s' }}>
            Your trusted partner in fighting cyber crimes. Report scams, track complaints, learn about security, and stay protected.
          </p>
        </div>
      </header>

      <section className="py-12 px-4 max-w-7xl mx-auto">
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
          {actionCards.map((card, index) =>
          <Card
            key={index}
            className="group border-2 border-primary/10 hover:border-primary/30 hover:shadow-[var(--shadow-cyber)] transition-all duration-300 hover:-translate-y-2 animate-fade-in"
            style={{ animationDelay: `${index * 0.1}s` }}>

              <CardContent className="p-8 text-center relative">
                <div className={`${card.bgColor} w-20 h-20 rounded-2xl flex items-center justify-center mx-auto mb-4 shadow-lg group-hover:scale-110 transition-transform duration-300`}>
                  <card.icon className="w-10 h-10 text-white" />
                </div>
                <h3 className="text-xl font-bold mb-2">{card.title}</h3>
                <p className="text-muted-foreground mb-6">{card.description}</p>
                {card.external ?
              <Button asChild className="w-full bg-gradient-to-r from-primary to-secondary hover:opacity-90 text-white btn-ripple">
                    <a href={card.link} target="_blank" rel="noopener noreferrer">{card.buttonText}</a>
                  </Button> :

              <Button asChild className="w-full bg-gradient-to-r from-primary to-secondary hover:opacity-90 text-white btn-ripple">
                    <Link to={card.link}>{card.buttonText}</Link>
                  </Button>
              }
              </CardContent>
            </Card>
          )}
        </div>
      </section>

      <section className="py-16 px-4 max-w-6xl mx-auto">
        <Card className="border-2 border-primary/20 shadow-[var(--shadow-card)]">
          <CardContent className="p-12">
            <div className="grid md:grid-cols-2 gap-12">
              <div>
                <div className="flex items-center gap-3 mb-6">
                  <div className="w-12 h-12 rounded-xl bg-primary/10 flex items-center justify-center">
                    <Shield className="w-6 h-6 text-primary" />
                  </div>
                  <h2 className="text-3xl font-bold bg-gradient-to-r from-primary to-secondary bg-clip-text text-transparent">Stay Safe Online</h2>
                </div>
                <ul className="space-y-4">
                  {["Never share your personal information with unknown sources", "Verify websites before making any payments", "Report suspicious activities immediately", "Keep your devices and software updated", "Use strong, unique passwords for all accounts"].map((tip, i) =>
                  <li key={i} className="flex items-start gap-3">
                      <div className="w-6 h-6 rounded-full bg-gradient-to-br from-primary to-secondary flex items-center justify-center mt-0.5">
                        <div className="w-2 h-2 rounded-full bg-white" />
                      </div>
                      <span className="text-muted-foreground">{tip}</span>
                    </li>
                  )}
                </ul>
              </div>
              <div>
                <div className="flex items-center gap-3 mb-6">
                  <div className="w-12 h-12 rounded-xl bg-secondary/10 flex items-center justify-center">
                    <Shield className="w-6 h-6 text-secondary" />
                  </div>
                  <h2 className="text-3xl font-bold bg-gradient-to-r from-secondary to-primary bg-clip-text text-transparent">Our Mission</h2>
                </div>
                <p className="text-muted-foreground leading-relaxed text-lg mb-6">
                  We are committed to creating a safer digital environment for everyone. Through education, awareness, and prompt action against cyber crimes, we work towards protecting individuals and organizations from online threats.
                </p>
                <p className="text-muted-foreground leading-relaxed text-lg">
                  Join us in our mission to make the internet a safer place. Together, we can build a community that stands strong against cyber threats and scams.
                </p>
              </div>
            </div>
          </CardContent>
        </Card>
      </section>

      <footer className="py-12 px-4 border-t bg-gradient-to-b from-background to-card/50 mt-16">
        <div className="max-w-6xl mx-auto text-center space-y-4">
          <img src={logo} alt="Logo" className="w-16 h-16 mx-auto object-contain opacity-80 -mt-[100px]" />
          <p className="text-muted-foreground text-lg bg-primary-foreground">© 2026 Cyber Suaksha for Scam. All rights reserved.</p>
          <p className="text-sm text-muted-foreground">Working towards a safer digital future for everyone</p>
        </div>
      </footer>
    </div>);

};

export default Index;