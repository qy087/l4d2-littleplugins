#pragma semicolon 1
#pragma newdecls required

#include <sdktools>

#if !defined _vscript_included
methodmap Address {}
#endif

#define PLUGIN_NAME			"l4d2_map_surface_props"
#define PLUGIN_VERSION		"1.0"
#define FIX_BRUSH			1
#define FIX_DISP			2

#define GAMEDATA_AUTOGEN	0

#if GAMEDATA_AUTOGEN
#include "include/l4d2_map_surface_props_gamedata.sp"
#endif

#define BSP_HEADER_CELLS	264

/*
 * SDKCallParamsWrapper / GameDataWrapper by Forgetest (Target5150)
 * https://github.com/Target5150/MoYu_Server_Stupid_Plugins
 * source: include/@Forgetest/gamedatawrapper.inc
 */
enum struct SDKCallParamsWrapper {
	SDKType type;
	SDKPassMethod pass;
	int decflags;
	int encflags;
}

methodmap GameDataWrapper < GameData {
	public GameDataWrapper(const char[] file) {
		GameData gd = new GameData(file);
		if (!gd) SetFailState("Missing gamedata \"%s\"", file);
		return view_as<GameDataWrapper>(gd);
	}

	property GameData Super {
		public get() { return view_as<GameData>(this); }
	}

	public int GetOffset(const char[] key) {
		int offset = this.Super.GetOffset(key);
		if (offset == -1) SetFailState("Missing offset \"%s\"", key);
		return offset;
	}

	public Address GetAddress(const char[] key) {
		Address ptr = this.Super.GetAddress(key);
		if (ptr == Address_Null) SetFailState("Missing address \"%s\"", key);
		return ptr;
	}

	public Address GetMemSig(const char[] key) {
		Address ptr = this.Super.GetMemSig(key);
		if (ptr == Address_Null) SetFailState("Missing signature \"%s\"", key);
		return ptr;
	}

	public Handle CreateSDKCallOrFail(
			SDKCallType type,
			SDKFuncConfSource src,
			const char[] name,
			const SDKCallParamsWrapper[] params = {},
			int numParams = 0,
			bool hasReturnValue = false,
			const SDKCallParamsWrapper ret = {}) {
		static const char k_sSDKFuncConfSource[SDKFuncConfSource][] = { "offset", "signature", "address" };
		Handle result;
		StartPrepSDKCall(type);
		if (!PrepSDKCall_SetFromConf(this, src, name))
			SetFailState("Missing %s \"%s\"", k_sSDKFuncConfSource[src], name);
		for (int i = 0; i < numParams; ++i)
			PrepSDKCall_AddParameter(params[i].type, params[i].pass, params[i].decflags, params[i].encflags);
		if (hasReturnValue)
			PrepSDKCall_SetReturnInfo(ret.type, ret.pass, ret.decflags, ret.encflags);
		if (!(result = EndPrepSDKCall()))
			SetFailState("Failed to prep sdkcall \"%s\"", name);
		return result;
	}
}

Address 
	g_pBSPData,
	g_pPhysVar,
	g_pPhysProps,
	g_pDispTreesVar,
	g_pDispCountVar;

Handle 
	g_hSDKGetSurfaceIndex;

int 
	g_iOffsetNumTextures,
	g_iOffsetMapSurfaces,
	g_iOffsetSurfaceProps,
	g_iSurfaceStride,
	g_iOffsetDispProps,
	g_iDispTreeSize;

int 
	g_iLumpCount,
	g_iLumpEntrySize,
	g_iLumpEntrySizeAlt,
	g_iLumpEntrySizeOld,
	g_iLumpTexinfo,
	g_iLumpFaces,
	g_iLumpFacesHdr;

int 
	g_iFaceSize,
	g_iFaceOffsetTexinfo,
	g_iFaceOffsetDispinfo,
	g_iTexinfoSize,
	g_iTexinfoOffsetTexdata;

int g_iMode;
StringMap g_smTexdataIndex;
bool g_bMapStarted;

methodmap CLevelData < Address
{
	public int NumTextures()
	{ return LoadFromAddress(this + view_as<Address>(g_iOffsetNumTextures), NumberType_Int32); }

	public Address Surface(int index)
	{
		Address pSurfaces = LoadFromAddress(this + view_as<Address>(g_iOffsetMapSurfaces), NumberType_Int32);
		return (pSurfaces == Address_Null) ? Address_Null : pSurfaces + view_as<Address>(index * g_iSurfaceStride);
	}

	public Address SurfaceName(int index)
	{
		Address pSurface = this.Surface(index);
		return (pSurface == Address_Null) ? Address_Null : LoadFromAddress(pSurface, NumberType_Int32);
	}

	public int GetProps(int index)
	{
		Address pSurface = this.Surface(index);
		return (pSurface == Address_Null) ? -1 : LoadFromAddress(pSurface + view_as<Address>(g_iOffsetSurfaceProps), NumberType_Int16);
	}

	public void SetProps(int index, int props)
	{
		Address pSurface = this.Surface(index);
		if (pSurface != Address_Null)
			StoreToAddress(pSurface + view_as<Address>(g_iOffsetSurfaceProps), props, NumberType_Int16);
	}

	public int IndexFor(int index)
	{
		char sTexture[PLATFORM_MAX_PATH], sSurfaceProp[64];
		if (!ReadName(this.SurfaceName(index), sTexture, sizeof(sTexture))
			|| !ResolveProp(sTexture, sSurfaceProp, sizeof(sSurfaceProp)))
			return -1;

		return SDKCall(g_hSDKGetSurfaceIndex, g_pPhysProps, sSurfaceProp);
	}
}

methodmap CDispTrees < Address
{
	public int GetProps(int index)
	{ return LoadFromAddress(this + view_as<Address>(index * g_iDispTreeSize + g_iOffsetDispProps), NumberType_Int16); }

	public void SetProps(int index, int props)
	{
		Address pProps = this + view_as<Address>(index * g_iDispTreeSize + g_iOffsetDispProps);
		StoreToAddress(pProps, props, NumberType_Int16);
		StoreToAddress(pProps + view_as<Address>(2), props, NumberType_Int16);
	}
}

methodmap CLevelFile < File
{
	public int Int16At(int pos)
	{
		int aBuf[1];
		return (this.Seek(pos, SEEK_SET) && this.Read(aBuf, 1, 2) == 1) ? (aBuf[0] & 0xFFFF) : -1;
	}

	public int Int32At(int pos)
	{
		int aBuf[1];
		return (this.Seek(pos, SEEK_SET) && this.Read(aBuf, 1, 4) == 1) ? aBuf[0] : -1;
	}
}

public Plugin myinfo = 
{
	name = "[L4D2] Map Surface Props",
	author = "qy087",
	description = "Rebuild map surface props on linux dedicated servers so terrain and brush surfaces get correct materials.",
	version = PLUGIN_VERSION,
	url = "https://github.com/qy087/l4d2-littleplugins",
}

public void OnPluginStart()
{
#if GAMEDATA_AUTOGEN
	vCheckGameDataFile();
#endif

	GameDataWrapper gd = new GameDataWrapper(PLUGIN_NAME);

	if (gd.Super.GetAddress("g_BSPData") == Address_Null)
	{
		LogMessage("[surfaceprops] not needed on this platform, skipped");
		delete gd;
		return;
	}

	g_pBSPData = gd.GetAddress("g_BSPData");
	g_pPhysVar = gd.GetAddress("physprops");
	g_pDispTreesVar = gd.GetAddress("g_pDispCollTrees");
	g_pDispCountVar = gd.GetAddress("g_DispCollTreeCount");

	g_iOffsetNumTextures = gd.GetOffset("CCollisionBSPData::numtextures");
	g_iOffsetMapSurfaces = gd.GetOffset("CCollisionBSPData::map_surfaces");
	g_iOffsetSurfaceProps = gd.GetOffset("CSurface_t::surfaceProps");
	g_iSurfaceStride = gd.GetOffset("CSurface_t::size");
	g_iOffsetDispProps = gd.GetOffset("CDispCollTree::surfaceProps");
	g_iDispTreeSize = gd.GetOffset("CDispCollTree::size");

	g_iLumpCount = gd.GetOffset("BSP::lump_count");
	g_iLumpEntrySize = gd.GetOffset("BSP::lump_entry_size");
	g_iLumpEntrySizeAlt = gd.GetOffset("BSP::lump_entry_size_alt");
	g_iLumpEntrySizeOld = gd.GetOffset("BSP::lump_entry_size_old");
	g_iLumpTexinfo = gd.GetOffset("BSP::lump_texinfo");
	g_iLumpFaces = gd.GetOffset("BSP::lump_faces");
	g_iLumpFacesHdr = gd.GetOffset("BSP::lump_faces_hdr");
	g_iFaceSize = gd.GetOffset("BSP::face_size");
	g_iFaceOffsetTexinfo = gd.GetOffset("BSP::face_offset_texinfo");
	g_iFaceOffsetDispinfo = gd.GetOffset("BSP::face_offset_dispinfo");
	g_iTexinfoSize = gd.GetOffset("BSP::texinfo_size");
	g_iTexinfoOffsetTexdata = gd.GetOffset("BSP::texinfo_offset_texdata");

	if (g_iOffsetNumTextures < 0 || g_iOffsetMapSurfaces < 0
		|| g_iOffsetSurfaceProps < 0 || g_iSurfaceStride <= 0
		|| g_iOffsetDispProps < 0 || g_iDispTreeSize <= 0
		|| g_iLumpCount <= 0 || g_iLumpEntrySize <= 0 || g_iLumpEntrySize % 4 != 0
		|| g_iLumpEntrySizeAlt <= 0 || g_iLumpEntrySizeAlt % 4 != 0
		|| g_iLumpEntrySizeOld <= 0 || g_iLumpEntrySizeOld % 4 != 0
		|| g_iLumpTexinfo < 0 || g_iLumpFaces < 0 || g_iLumpFacesHdr < 0
		|| g_iFaceSize <= 0 || g_iFaceSize % 4 != 0
		|| g_iFaceOffsetTexinfo < 0 || g_iFaceOffsetDispinfo < 0
		|| g_iTexinfoSize <= 0 || g_iTexinfoOffsetTexdata < 0
		|| g_iTexinfoOffsetTexdata % 4 != 0)
	{
		LogError("[surfaceprops] invalid gamedata offsets, skipped");
		delete gd;
		return;
	}

	static const SDKCallParamsWrapper kParams[] = {
		{ SDKType_String, SDKPass_Pointer, 0, 0 }
	};
	static const SDKCallParamsWrapper kRet = { SDKType_PlainOldData, SDKPass_Plain, 0, 0 };

	g_hSDKGetSurfaceIndex = gd.CreateSDKCallOrFail(SDKCall_Raw, SDKConf_Virtual,
		"IPhysicsSurfaceProps::GetSurfaceIndex", kParams, sizeof(kParams), true, kRet);

	delete gd;

	g_smTexdataIndex = new StringMap();


	CreateConVarHook(
		"surfaceprops_fix",
		"3",
		"Linux 症状: 冰面不滑, 坦克不丢木桩. 0 = 关闭, 1 = 修冰面不滑, 2 = 修坦克不丢木桩, 3 = 都修 "
		... "| Linux: ice not slippery, tank never throws wooden rock. 0 = off, 1 = fix ice, 2 = fix wooden rock, 3 = both",
		FCVAR_NONE,
		true, 0.0, true, 3.0,
		ConVarChanged_Cvars);
}

public void OnMapStart()
{
	g_bMapStarted = true;

	if (g_iMode & (FIX_BRUSH | FIX_DISP))
		vApply();
}


void ConVarChanged_Cvars(ConVar convar, const char[] sOldValue, const char[] sNewValue)
{
	g_iMode = convar.IntValue;

	if (g_bMapStarted && (g_iMode & (FIX_BRUSH | FIX_DISP)))
		vApply();
}

void vApply()
{
	if (g_hSDKGetSurfaceIndex == null || g_pBSPData == Address_Null || g_pPhysVar == Address_Null)
		return;

	g_pPhysProps = LoadFromAddress(g_pPhysVar, NumberType_Int32);
	if (g_pPhysProps == Address_Null)
		return;


	LogMessage("[surfaceprops] apply mode=%d (1=ground 2=terrain 3=both)", g_iMode);

	if (g_iMode & FIX_BRUSH)
		vFixBrushes();

	if (g_iMode & FIX_DISP)
		vFixDisplacements();
}

void vFixBrushes()
{
	CLevelData level = view_as<CLevelData>(g_pBSPData);
	int iCount = level.NumTextures();

	if (iCount <= 0 || iCount > 4096)
	{
		LogError("[surfaceprops] invalid brush surface data (numtextures=%d), skipped", iCount);
		return;
	}

	int iUpdated = 0, iMissed = 0;

	for (int i = 0; i < iCount; ++i)
	{
		int iIndex = level.IndexFor(i);
		if (iIndex < 0)
		{
			++iMissed;
			continue;
		}

		if (level.GetProps(i) == iIndex)
			continue;

		level.SetProps(i, iIndex);
		++iUpdated;
	}

	LogMessage("[surfaceprops] brush surfaces=%d updated=%d no_material=%d",
		iCount, iUpdated, iMissed);
}

void vFixDisplacements()
{
	CDispTrees trees = view_as<CDispTrees>(LoadFromAddress(g_pDispTreesVar, NumberType_Int32));
	int iDispCount = LoadFromAddress(g_pDispCountVar, NumberType_Int32);

	if (iDispCount <= 0)
		return;

	if (view_as<Address>(trees) == Address_Null || iDispCount > 65536)
	{
		LogError("[surfaceprops] invalid displacement state (count=%d), skipped", iDispCount);
		return;
	}

	CLevelData level = view_as<CLevelData>(g_pBSPData);
	int iNumTextures = level.NumTextures();
	if (iNumTextures <= 0)
	{
		LogError("[surfaceprops] invalid BSP surface data, skipped");
		return;
	}

	char sMap[64], sPath[PLATFORM_MAX_PATH];
	GetCurrentMap(sMap, sizeof(sMap));
	FormatEx(sPath, sizeof(sPath), "maps/%s.bsp", sMap);

	CLevelFile hBsp = view_as<CLevelFile>(OpenFile(sPath, "rb", true));
	if (hBsp == null)
	{
		LogError("[surfaceprops] cannot open \"%s\"", sPath);
		return;
	}

	int iLumpTexinfo, iLumpFaces, iTexinfoLen, iFacesLen;
	if (!ReadLumps(hBsp, iLumpTexinfo, iTexinfoLen, iLumpFaces, iFacesLen))
	{
		LogError("[surfaceprops] \"%s\" is not a valid BSP", sPath);
		delete hBsp;
		return;
	}

	if (iTexinfoLen % g_iTexinfoSize != 0 || iFacesLen % g_iFaceSize != 0)
		LogMessage("[surfaceprops] lump size not aligned (texinfo=%d, faces=%d), truncated", iTexinfoLen, iFacesLen);

	int iTexinfoCount = iTexinfoLen / g_iTexinfoSize;
	int iFaceCount = iFacesLen / g_iFaceSize;

	delete g_smTexdataIndex;
	g_smTexdataIndex = new StringMap();

	char sKey[16];
	int iUpdated = 0, iMissed = 0, iBadTexdata = 0;

	for (int iFace = 0; iFace < iFaceCount; ++iFace)
	{
		int iFacePos = iLumpFaces + iFace * g_iFaceSize;

		int iDispInfo = hBsp.Int16At(iFacePos + g_iFaceOffsetDispinfo);
		if (iDispInfo < 0 || iDispInfo == 0xFFFF || iDispInfo >= iDispCount)
			continue;

		int iTexInfo = hBsp.Int16At(iFacePos + g_iFaceOffsetTexinfo);
		if (iTexInfo < 0 || iTexInfo >= iTexinfoCount)
			continue;

		int iTexData = hBsp.Int32At(iLumpTexinfo + iTexInfo * g_iTexinfoSize + g_iTexinfoOffsetTexdata);
		if (iTexData < 0 || iTexData >= iNumTextures)
		{
			++iBadTexdata;
			continue;
		}

		IntToString(iTexData, sKey, sizeof(sKey));

		int iIndex;
		if (!g_smTexdataIndex.GetValue(sKey, iIndex))
		{
			iIndex = level.IndexFor(iTexData);
			g_smTexdataIndex.SetValue(sKey, iIndex);

			if (iIndex < 0)
				++iMissed;
		}

		if (iIndex < 0 || trees.GetProps(iDispInfo) == iIndex)
			continue;

		trees.SetProps(iDispInfo, iIndex);
		++iUpdated;
	}

	delete hBsp;

	LogMessage("[surfaceprops] displacements=%d faces=%d updated=%d no_material=%d bad_texdata=%d",
		iDispCount, iFaceCount, iUpdated, iMissed, iBadTexdata);
}

bool ReadLumps(File hFile, int &iLumpTexinfo, int &iTexinfoLen, int &iLumpFaces, int &iFacesLen)
{
	int aBuf[BSP_HEADER_CELLS];

	int iFileSize = 0;
	if (hFile.Seek(0, SEEK_END))
		iFileSize = hFile.Position;

	if (hFile.Seek(0, SEEK_SET) == false || hFile.Read(aBuf, BSP_HEADER_CELLS, 4) < BSP_HEADER_CELLS)
		return false;

	if (aBuf[0] != 0x50534256)
		return false;

	int iVersion = aBuf[1];
	int aFaceLumps[2];
	aFaceLumps[0] = g_iLumpFaces;
	aFaceLumps[1] = (iVersion >= 21) ? g_iLumpFacesHdr : -1;


	for (int iPass = 0; iPass < 2; ++iPass)
	{
		bool bStrict = (iPass == 0);

		for (int iLayout = 0; iLayout < 3; ++iLayout)
		{
			int iEntrySize = (iLayout == 0) ? g_iLumpEntrySize : ((iLayout == 1) ? g_iLumpEntrySizeAlt : g_iLumpEntrySizeOld);
			int iFieldCells = iEntrySize / 4;
			int iOfsCell = (iLayout == 0) ? 1 : 0;
			int iLenCell = (iLayout == 0) ? 2 : 1;

			int iBaseTexinfo = 2 + g_iLumpTexinfo * iFieldCells;
			int iTexinfoOfs = aBuf[iBaseTexinfo + iOfsCell];
			int iTexinfoSize = aBuf[iBaseTexinfo + iLenCell];

			if (iTexinfoOfs <= 0 || iTexinfoSize <= 0 || iTexinfoSize > 0x4000000
				|| (iFileSize > 0 && iTexinfoOfs + iTexinfoSize > iFileSize)
				|| (bStrict && iTexinfoSize % g_iTexinfoSize != 0))
				continue;

			for (int k = 0; k < 2; ++k)
			{
				if (aFaceLumps[k] < 0)
					continue;

				int iBase = 2 + aFaceLumps[k] * iFieldCells;
				int iFacesOfs = aBuf[iBase + iOfsCell];
				int iFacesSize = aBuf[iBase + iLenCell];

				if (iFacesOfs <= 0 || iFacesSize <= 0 || iFacesSize > 0x4000000
					|| (iFileSize > 0 && iFacesOfs + iFacesSize > iFileSize)
					|| (bStrict && iFacesSize % g_iFaceSize != 0))
					continue;

				iLumpTexinfo = iTexinfoOfs;
				iTexinfoLen = iTexinfoSize;
				iLumpFaces = iFacesOfs;
				iFacesLen = iFacesSize;

				LogMessage("[surfaceprops] BSP version=%d entry=%d texinfo=(%d,%d) faces=(%d,%d,%d)%s",
					iVersion, iEntrySize, iTexinfoOfs, iTexinfoSize, aFaceLumps[k], iFacesOfs, iFacesSize,
					bStrict ? "" : " relaxed");
				return true;
			}
		}
	}

	LogError("[surfaceprops] no valid lump table (version=%d size=%d) head=(%d,%d,%d,%d) (%d,%d,%d,%d)",
		iVersion, iFileSize, aBuf[2], aBuf[3], aBuf[4], aBuf[5], aBuf[6], aBuf[7], aBuf[8], aBuf[9]);
	return false;
}

bool ReadName(Address pName, char[] sBuffer, int iMaxLen)
{
	sBuffer[0] = '\0';
	if (pName == Address_Null)
		return false;

	int i = 0;
	for (char c = LoadFromAddress(pName, NumberType_Int8); c && i < iMaxLen - 1; c = LoadFromAddress(pName + view_as<Address>(++i), NumberType_Int8))
		sBuffer[i] = c;

	sBuffer[i] = '\0';
	ReplaceString(sBuffer, iMaxLen, "\\", "/");
	vToLower(sBuffer);

	return sBuffer[0] != '\0';
}

bool ResolveProp(const char[] sTexture, char[] sSurfaceProp, int iMaxLen)
{
	char sPath[PLATFORM_MAX_PATH];
	FormatEx(sPath, sizeof(sPath), "materials/%s.vmt", sTexture);

	KeyValues hKv = new KeyValues("");
	hKv.JumpToKey("vmt", true);

	sSurfaceProp[0] = '\0';
	if (LoadVmt(hKv, sPath))
		hKv.GetString("$surfaceprop", sSurfaceProp, iMaxLen);

	delete hKv;

	return sSurfaceProp[0] != '\0';
}

bool LoadVmt(KeyValues hKv, const char[] sPath)
{
	if (!hKv.ImportFromFile(sPath))
		return false;

	vExpandPatch(hKv);
	return true;
}

void vExpandPatch(KeyValues hKv)
{
	char sSection[64];
	KeyValues hPatches = new KeyValues("");

	int iDepth = 0;
	while (iDepth < 10 && hKv.GetSectionName(sSection, sizeof(sSection)) && StrEqual(sSection, "patch", false))
	{
		vApplyPatchKeys(hKv, hPatches);
		hPatches.Import(hKv);

		char sParent[PLATFORM_MAX_PATH];
		hKv.GetString("include", sParent, sizeof(sParent));
		if (!sParent[0])
			hKv.GetString("$include", sParent, sizeof(sParent));
		hKv.DeleteKey("include");
		hKv.DeleteKey("$include");
		if (!sParent[0])
		{
			LogError("[surfaceprops] VMT patch file without include, skipped");
			break;
		}

		vFixPath(sParent, sizeof(sParent));

		hKv.DeleteThis();
		hKv.JumpToKey("vmt", true);
		if (!hKv.ImportFromFile(sParent))
		{
			LogError("[surfaceprops] cannot import \"%s\"", sParent);
			break;
		}

		++iDepth;
	}

	vApplyPatchKeys(hKv, hPatches);
	delete hPatches;
}

void vApplyPatchKeys(KeyValues hKv, KeyValues hPatches)
{
	if (hPatches.JumpToKey("insert"))
	{
		vInsertKeys(hKv, hPatches, false);
		hPatches.GoBack();
	}

	if (hPatches.JumpToKey("replace"))
	{
		vInsertKeys(hKv, hPatches, true);
		hPatches.GoBack();
	}
}

void vInsertKeys(KeyValues hDest, KeyValues hSrc, bool bOnlyExisting)
{
	if (!hSrc.GotoFirstSubKey(false))
		return;

	char sName[128], sValue[512];

	do
	{
		hSrc.GetSectionName(sName, sizeof(sName));
		if (!hDest.JumpToKey(sName, !bOnlyExisting))
			continue;

		switch (hSrc.GetDataType(NULL_STRING))
		{
			case KvData_String:
			{
				hSrc.GetString(NULL_STRING, sValue, sizeof(sValue));
				hDest.SetString(NULL_STRING, sValue);
			}
			case KvData_Int, KvData_Ptr:
			{
				hDest.SetNum(NULL_STRING, hSrc.GetNum(NULL_STRING));
			}
			case KvData_Float:
			{
				hDest.SetFloat(NULL_STRING, hSrc.GetFloat(NULL_STRING));
			}
		}

		hDest.GoBack();
	}
	while (hSrc.GotoNextKey(false));

	hSrc.GoBack();

	if (bOnlyExisting && hDest.GotoFirstSubKey(true))
	{
		do
		{
			hDest.GetSectionName(sName, sizeof(sName));
			if (!hSrc.JumpToKey(sName))
				continue;

			if (hSrc.GetDataType(NULL_STRING) != KvData_None)
				vInsertKeys(hDest, hSrc, bOnlyExisting);

			hSrc.GoBack();
		}
		while (hDest.GotoNextKey(true));

		hDest.GoBack();
	}
}

void vFixPath(char[] sPath, int iMaxLen)
{
	ReplaceString(sPath, iMaxLen, "\\", "/");
	vToLower(sPath);

	if (StrContains(sPath, "materials/", false) != 0)
	{
		char sTemp[PLATFORM_MAX_PATH];
		FormatEx(sTemp, sizeof(sTemp), "materials/%s", sPath);
		strcopy(sPath, iMaxLen, sTemp);
	}

	if (!EndsWith(sPath, ".vmt"))
		StrCat(sPath, iMaxLen, ".vmt");
}

void vToLower(char[] sText)
{
	for (int i = 0; sText[i] != '\0'; ++i)
	{
		if (sText[i] >= 'A' && sText[i] <= 'Z')
			sText[i] = sText[i] + ('a' - 'A');
	}
}

bool EndsWith(const char[] sText, const char[] sSuffix)
{
	int iLength = strlen(sText), iSuffixLength = strlen(sSuffix);
	return iLength >= iSuffixLength && StrEqual(sText[iLength - iSuffixLength], sSuffix);
}

/*
 * CreateConVarHook by Forgetest (Target5150)
 * https://github.com/Target5150/MoYu_Server_Stupid_Plugins
 */
stock ConVar CreateConVarHook(const char[] name,
	const char[] defaultValue,
	const char[] description="",
	int flags=0,
	bool hasMin=false, float min=0.0,
	bool hasMax=false, float max=0.0,
	ConVarChanged callback)
{
	ConVar cv = CreateConVar(name, defaultValue, description, flags, hasMin, min, hasMax, max);

	Call_StartFunction(INVALID_HANDLE, callback);
	Call_PushCell(cv);
	Call_PushNullString();
	Call_PushNullString();
	Call_Finish();

	cv.AddChangeHook(callback);

	return cv;
}
