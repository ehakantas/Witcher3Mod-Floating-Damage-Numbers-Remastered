/***********************************************************************/
/**  Floating Damage Numbers [Remastered] - display (STEP 3)
/**  Shows numbers through the vanilla Oneliners HUD module and lifts
/**  them above the enemy. All state lives on the module, which the game
/**  recreates on load, so nothing can drift from the real game state.
/**  Prefix: DMN / dmn_
/***********************************************************************/

struct SDMN_Number
{
	var id     : int;
	var target : CActor;
	var born   : float;
	var slot   : int;
};

struct SDMN_DoTAcc
{
	var victim : CActor;
	var acc    : float;
	var next   : float;
	var last   : float;
	var kind   : EDMN_HitKind;
};

// Tuning constants (no settings menu yet).
function DMN_MaxNumbers() : int      { return 12; }
function DMN_Lifetime() : float      { return 1.2; }   // seconds on screen
function DMN_StartOffset() : float   { return 30; }    // start height above the base screen position (vanilla chatter: 90)
function DMN_ShiftX() : float        { return 0; }     // constant sideways shift (right)
function DMN_RisePixels() : float    { return 60; }    // total float-up
function DMN_IdBase() : int          { return 880000; } // oneliner ID range 880000..880099
function DMN_DoTInterval() : float   { return 1.0; }   // seconds between DoT ticks
function DMN_DoTStaleAfter() : float { return 5.0; }   // forget a DoT accumulator after this idle time
function DMN_CritSizeBonus() : int   { return 10; }

function DMN_Color( kind : EDMN_HitKind ) : string
{
	switch ( kind )
	{
		case DMN_Crit:       return "#E6E033";
		case DMN_Sign:       return "#9139D0"; // unknown sign
		case DMN_SignAard:   return "#88CBEC";
		case DMN_SignIgni:   return "#F65713";
		case DMN_SignYrden:  return "#9139D0";
		case DMN_SignQuen:   return "#F0CB75";
		case DMN_Bomb:       return "#C70505";
		case DMN_Bolt:       return "#FFFFFF";
		case DMN_DoT:        return "#99FF99"; // other / unknown DoT
		case DMN_DotBleed:   return "#D32727";
		case DMN_DotBurn:    return "#F65713";
		case DMN_DotPoison:  return "#46C846";
	}
	return "#E3DEDE"; // normal
}

// Same scale the vanilla module applies (hudModuleOneliners.ws OnConfigUI).
function DMN_OnelinerScale() : int
{
	var cfg : CInGameConfigWrapper;

	cfg = (CInGameConfigWrapper)theGame.GetInGameConfigWrapper();
	if ( !cfg )
		return 0;

	return StringToInt( cfg.GetVarValue( 'Hud', 'OnelinerScale' ) );
}

function DMN_Format( kind : EDMN_HitKind, text : string ) : string
{
	var size : string;

	// The module already wraps text in <font size='25 + scale'>; only crits override it.
	if ( kind == DMN_Crit )
		size = " size='" + IntToString( 25 + DMN_OnelinerScale() + DMN_CritSizeBonus() ) + "'";

	return "<font color='" + DMN_Color( kind ) + "'" + size + ">" + text + "</font>";
}

function DMN_GetModule() : CR4HudModuleOneliners
{
	var hud : CR4ScriptedHud;

	hud = (CR4ScriptedHud)theGame.GetHud();
	if ( !hud )
		return NULL;

	return (CR4HudModuleOneliners)hud.GetHudModule( "OnelinersModule" );
}


/* ---------------------------------------------------------------------
   State on the Oneliners module
--------------------------------------------------------------------- */

@addField(CR4HudModuleOneliners)
var dmn_numbers : array< SDMN_Number >;

@addField(CR4HudModuleOneliners)
var dmn_dots : array< SDMN_DoTAcc >;

@addField(CR4HudModuleOneliners)
var dmn_nextId : int;

@addMethod(CR4HudModuleOneliners)
function DMN_RemoveAt( i : int )
{
	OnRemoveOneliner( dmn_numbers[i].id );
	dmn_numbers.Erase( i );
}

@addMethod(CR4HudModuleOneliners)
function DMN_Show( target : CActor, kind : EDMN_HitKind, text : string )
{
	var n : SDMN_Number;

	if ( !target )
		return;

	// Cap: drop the oldest numbers first.
	while ( dmn_numbers.Size() >= DMN_MaxNumbers() )
		DMN_RemoveAt( 0 );

	n.id     = DMN_IdBase() + dmn_nextId;
	n.target = target;
	n.born   = theGame.GetEngineTimeAsSeconds();
	n.slot   = dmn_nextId % 3;
	dmn_nextId = ( dmn_nextId + 1 ) % 100;

	dmn_numbers.PushBack( n );
	OnCreateOneliner( target, DMN_Format( kind, text ), n.id );
}

// DoT arrives in fractions of a point: accumulate, show whole points once per interval.
@addMethod(CR4HudModuleOneliners)
function DMN_AddDoT( victim : CActor, kind : EDMN_HitKind, dmg : float )
{
	var i, whole : int;
	var now      : float;
	var rec    : SDMN_DoTAcc;

	now = theGame.GetEngineTimeAsSeconds();

	for ( i = 0; i < dmn_dots.Size(); i += 1 )
	{
		if ( dmn_dots[i].victim == victim && dmn_dots[i].kind == kind )
			break;
	}

	if ( i == dmn_dots.Size() )
	{
		rec.victim = victim;
		rec.kind   = kind;
		rec.acc    = 0;
		rec.next   = now;
		dmn_dots.PushBack( rec );
	}

	dmn_dots[i].acc  += dmg;
	dmn_dots[i].last  = now;

	whole = FloorF( dmn_dots[i].acc );
	if ( whole >= 1 && now >= dmn_dots[i].next )
	{
		dmn_dots[i].acc  -= whole;
		dmn_dots[i].next  = now + DMN_DoTInterval();
		DMN_Show( victim, kind, IntToString( whole ) );
	}
}

// Every tick, after the vanilla positioning: lift our numbers and expire old ones.
@wrapMethod(CR4HudModuleOneliners)
function OnTick( timeDelta : float )
{
	var i       : int;
	var now     : float;
	var age     : float;
	var pos     : Vector;
	var sprite  : CScriptedFlashSprite;

	wrappedMethod( timeDelta );

	now = theGame.GetEngineTimeAsSeconds();

	for ( i = dmn_numbers.Size() - 1; i >= 0; i -= 1 )
	{
		age = now - dmn_numbers[i].born;

		if ( !dmn_numbers[i].target || age >= DMN_Lifetime() )
		{
			DMN_RemoveAt( i );
			continue;
		}

		sprite = GetModuleFlash().GetChildFlashSprite( "mcOneliner" + IntToString( dmn_numbers[i].id ) );
		if ( sprite && GetBaseScreenPosition( pos, dmn_numbers[i].target, NULL, 0, true ) )
		{
			// Replace vanilla's fixed -90 px start with ours, add the float-up and a small sideways spread.
			pos.X += DMN_ShiftX() + ( dmn_numbers[i].slot - 1 ) * 40;
			pos.Y -= DMN_StartOffset() + DMN_RisePixels() * ( age / DMN_Lifetime() );
			sprite.SetPosition( pos.X, pos.Y );
		}
	}

	for ( i = dmn_dots.Size() - 1; i >= 0; i -= 1 )
	{
		if ( !dmn_dots[i].victim || now - dmn_dots[i].last > DMN_DoTStaleAfter() )
			dmn_dots.Erase( i );
	}
}


/* ---------------------------------------------------------------------
   Entry point used by dmn_core.ws
--------------------------------------------------------------------- */

function DMN_Report( victim : CActor, kind : EDMN_HitKind, dmg : float )
{
	var module : CR4HudModuleOneliners;
	var whole  : int;

	if ( !victim )
		return;

	// Nothing during dialogues, cutscenes, fades.
	if ( theGame.IsDialogOrCutscenePlaying() || theGame.IsBlackscreenOrFading() )
		return;

	module = DMN_GetModule();
	if ( !module )
		return;

	if ( DMN_IsDoTKind( kind ) )
	{
		module.DMN_AddDoT( victim, kind, dmg );
		return;
	}

	whole = RoundF( dmg );
	if ( whole < 1 )
		whole = 1;

	module.DMN_Show( victim, kind, IntToString( whole ) );
}
