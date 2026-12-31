using System.Runtime.InteropServices;
using Microsoft.Windows.Widgets.Providers;
using TodoWidget;
using WinRT;

// Windows starts this program when the Widgets board wants the widget, and then
// asks COM for the provider.

const uint CLSCTX_LOCAL_SERVER = 4;
const uint REGCLS_MULTIPLEUSE = 1;

[DllImport("ole32.dll")]
static extern int CoRegisterClassObject(
    in Guid classId,
    [MarshalAs(UnmanagedType.Interface)] IClassFactory factory,
    uint context,
    uint flags,
    out uint cookie);

var provider = new TodoWidgetProvider();
Marshal.ThrowExceptionForHR(CoRegisterClassObject(
    TodoWidgetProvider.ClassId,
    new ProviderFactory(provider),
    CLSCTX_LOCAL_SERVER,
    REGCLS_MULTIPLEUSE,
    out _));
provider.Unused.WaitOne();

[ComImport, Guid("00000001-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IClassFactory
{
    [PreserveSig]
    int CreateInstance(IntPtr outer, in Guid interfaceId, out IntPtr instance);

    [PreserveSig]
    int LockServer(bool shouldLock);
}

[ComVisible(true)]
class ProviderFactory(IWidgetProvider provider) : IClassFactory
{
    const int CLASS_E_NOAGGREGATION = unchecked((int)0x80040110);

    public int CreateInstance(IntPtr outer, in Guid interfaceId, out IntPtr instance)
    {
        instance = IntPtr.Zero;
        if (outer != IntPtr.Zero) return CLASS_E_NOAGGREGATION;
        var inspectable = MarshalInspectable<IWidgetProvider>.FromManaged(provider);
        try
        {
            return Marshal.QueryInterface(inspectable, in interfaceId, out instance);
        }
        finally
        {
            Marshal.Release(inspectable);
        }
    }

    public int LockServer(bool shouldLock) => 0;
}
