#include "config.h"
#include <stdio.h>
#include <stdlib.h>
#include <locale.h>
#include <libintl.h>
#define _(s) gettext(s)
int main(int argc,char **argv) {
    setlocale(LC_ALL,"");
    bindtextdomain(PACKAGE,LOCALEDIR);
    textdomain(PACKAGE);
    /* TRANSLATORS: Greeting displayed at startup. */
    puts(_("Welcome to our laboratory"));
    puts(_("Translation updated"));
#ifdef ENABLE_EXTRA
    puts(_("Additional information"));
#endif
    int start=argc>1?atoi(argv[1]):1;
    int end=argc>1?start:3;
    if(start<0) return 2;
    for(int n=start;n<=end;n++)
        printf(ngettext("Processed %d file\n","Processed %d files\n",n),n);
    return fflush(stdout)==EOF?1:0;
}
