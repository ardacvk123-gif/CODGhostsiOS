// Windowed macOS host for the same translated code, for testing without a phone.

#include <rex/app/title_app.h>

#include "generated/default/codghosts_init.h"
#include "install_content.h"
#include "renderer_options.h"

void StartInputScript();  // input_script.cpp

class CodghostsApp : public rex::app::TitleApp {
 public:
  CodghostsApp() : TitleApp("codghosts", kPPCImageConfig) {
    codghosts::PreferSynchronousShaderCompilation();
  }

 protected:
  rex::Result<void> OnTitleLaunch(rex::kernel::TitleRuntime& title) override {
    codghosts::InstallDiscContent(title, root.Get());
    StartInputScript();
    return TitleApp::OnTitleLaunch(title);
  }
};

REX_TITLE_APP(CodghostsApp)
