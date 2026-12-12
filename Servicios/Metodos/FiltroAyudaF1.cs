using System.Windows.Forms;

namespace Servicios.Metodos {
    public sealed class FiltroAyudaF1 : IMessageFilter {
        const int WM_KEYDOWN = 0x100;

        public bool PreFilterMessage(ref Message m) {
            if (m.Msg != WM_KEYDOWN || (Keys)(int)m.WParam != Keys.F1) {
                return false;
            }

            Form formulario = Control.FromHandle(m.HWnd)?.FindForm();
            if (formulario == null) {
                return false;
            }

            AyudaManual.AbrirParaFormulario(formulario);
            return true;
        }
    }
}